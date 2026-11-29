function Invoke-FanartTVRequest {
<#
    .SYNOPSIS
        Makes an API request to the Fanart.tv API

    .DESCRIPTION
        The Invoke-FanartTVRequest cmdlet invokes an API request to the Fanart.tv API

        This is an internal function that is used by all public functions

        The Fanart.tv API is read-only, only GET requests are supported. Requests that fail
        because of rate limiting or a temporary server error are retried

        The project key is sent in the api-key header & the personal key is sent in the
        client-key header, the keys are never added to the url

    .PARAMETER Method
        Defines the type of API method to use

        Allowed values:
        'GET'

    .PARAMETER ResourceURI
        Defines the resource uri (url) path to use when creating the API call

        The path is appended to the base URI defined by Add-FanartTVBaseURI

    .PARAMETER UriFilter
        Hashtable of query string parameters to append to the resource uri

        Arrays are sent as comma separated lists, dates are converted to UTC,
        and booleans are sent as lowercase true\false values

    .PARAMETER Headers
        Hashtable of additional request headers

        The api-key & client-key headers cannot be overwritten

    .EXAMPLE
        Invoke-FanartTVRequest -Method GET -ResourceURI '/movies/550'

        Invoke a rest method against the defined resource

    .EXAMPLE
        Invoke-FanartTVRequest -ResourceURI '/movies/latest' -UriFilter @{ date = 1771657200 }

        Invoke a rest method against the defined resource using the provided query parameters

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.FanartTV/site/Internal/Invoke-FanartTVRequest.html
#>

    [CmdletBinding()]
    param (
        [Parameter()]
        [ValidateSet('GET')]
        [string]$Method = 'GET',

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$ResourceURI,

        [Parameter()]
        [hashtable]$UriFilter,

        [Parameter()]
        [hashtable]$Headers
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

        $BaseUri = Get-FanartTVBaseURI -WarningAction SilentlyContinue
        $ApiKeys = Get-FanartTVAPIKey -AsPlainText -WarningAction SilentlyContinue
        if (-not $BaseUri -or -not $ApiKeys -or (-not $ApiKeys.ProjectKey -and -not $ApiKeys.PersonalKey)) {
            throw "No authentication method or base uri found, please run Add-FanartTVAPIKey & Add-FanartTVBaseURI to continue"
        }

        # Windows PowerShell does not always negotiate TLS 1.2 by default
        if ($PSEdition -eq 'Desktop') {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        }

        $RequestHeaders = @{}
        foreach ($Key in $Headers.Keys) {
            if ($Key -notin 'api-key', 'client-key') { $RequestHeaders[$Key] = $Headers[$Key] }
        }
        $RequestHeaders['Accept'] = 'application/json'

        # The project key is sent as the api-key & the personal key is sent as the client-key
        if ($ApiKeys.ProjectKey)    { $RequestHeaders['api-key']    = $ApiKeys.ProjectKey }
        if ($ApiKeys.PersonalKey)   { $RequestHeaders['client-key'] = $ApiKeys.PersonalKey }
        $ApiKeys = $null

        $ResourceURI = '/' + $ResourceURI.TrimStart('/')

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $QueryString    = ConvertTo-FanartTVQueryString -UriFilter $UriFilter
        $TargetUri      = $BaseUri + $ResourceURI
        if ($QueryString) { $TargetUri = $TargetUri + '?' + $QueryString }

        $InvokeParams = @{
            Method          = $Method
            Uri             = $TargetUri
            Headers         = $RequestHeaders
            UserAgent       = $FanartTVModuleUserAgent
            UseBasicParsing = $true
            ErrorAction     = 'Stop'
        }

        # Keeps the API keys out of the debug variable
        $DebugParams = @{} + $InvokeParams
        $DebugParams.Headers = @{} + $RequestHeaders
        foreach ($KeyHeader in 'api-key', 'client-key') {
            if ($DebugParams.Headers.ContainsKey($KeyHeader)) { $DebugParams.Headers[$KeyHeader] = '*******' }
        }
        Set-Variable -Name $ParameterName -Value $DebugParams -Scope Global -Force -Confirm:$false

        $RetryCount = 0
        $RetryMax   = 3
        $Response   = $null

        while ($null -eq $Response) {

            try {
                $WebResponse    = Invoke-WebRequest @InvokeParams
                $Bytes          = $WebResponse.RawContentStream.ToArray()
                $ContentType    = "$($WebResponse.Headers['Content-Type'])"

                # Windows PowerShell decodes responses without a charset as ISO-8859-1
                $Content = [System.Text.Encoding]::UTF8.GetString($Bytes)

                if ($ContentType -match 'json' -or $Content.TrimStart() -match '^[\{\[]') {
                    if ($Content.Trim()) { $Response = $Content | ConvertFrom-Json }

                    # An array with zero or one item is not returned as an array when it is converted from JSON
                    if ($Content.TrimStart().StartsWith('[')) { $Response = @($Response | Where-Object { $null -ne $_ }) }
                }
                else { $Response = $Content }

                if ($null -eq $Response -or ($Response -is [string] -and -not $Response.Trim())) { $Response = [PSCustomObject]@{} }
            }
            catch {

                $ErrorRecord    = $_
                $StatusCode     = $null
                $RetryAfter     = $null

                if ($ErrorRecord.Exception.Response) {
                    $StatusCode = [int]$ErrorRecord.Exception.Response.StatusCode
                    try {
                        $ResponseHeaders = $ErrorRecord.Exception.Response.Headers
                        if ($ResponseHeaders.GetType().Name -eq 'HttpResponseHeaders') {
                            if ($ResponseHeaders.RetryAfter.Delta) { $RetryAfter = [int]$ResponseHeaders.RetryAfter.Delta.TotalSeconds }
                        }
                        elseif ($ResponseHeaders['Retry-After']) { $RetryAfter = [int]$ResponseHeaders['Retry-After'] }
                    }
                    catch { Write-Verbose "[ $FunctionName ] - Unable to read the Retry-After header" }
                }

                # Prefer the error detail returned by the API, such as {"error": "Movie not found"}
                $Detail = $ErrorRecord.Exception.Message
                if ($ErrorRecord.ErrorDetails.Message) {
                    try {
                        $ApiError = $ErrorRecord.ErrorDetails.Message | ConvertFrom-Json -ErrorAction Stop
                        if ($ApiError.error)                    { $Detail = "$($ApiError.error)" }
                        elseif ($ApiError.'error message')      { $Detail = "$($ApiError.'error message')" }
                        elseif ($ApiError.message)              { $Detail = "$($ApiError.message)" }
                        else                                    { $Detail = $ErrorRecord.ErrorDetails.Message }
                    }
                    catch { $Detail = $ErrorRecord.ErrorDetails.Message }
                }

                $Retryable = ( $null -eq $StatusCode ) -or ( $StatusCode -in 429, 502, 503, 504 )

                if (-not $Retryable) {
                    Write-Warning 'The [ Invoke_FanartTVRequest_Parameters & CmdletName_Parameters ] variables can provide extra details'
                    switch ($StatusCode) {
                        401     { throw "Invoke-FanartTVRequest : [ 401 ] Unauthorized, verify the API keys - [ $ResourceURI ]" }
                        403     { throw "Invoke-FanartTVRequest : [ 403 ] Forbidden, the API keys are not allowed to access this resource - [ $ResourceURI ]" }
                        404     { throw "Invoke-FanartTVRequest : [ 404 ] $Detail - [ $ResourceURI ]" }
                        default { throw "Invoke-FanartTVRequest : [ $StatusCode ] $Detail - [ $ResourceURI ]" }
                    }
                }

                $RetryCount++
                if ($RetryCount -ge $RetryMax) {
                    throw "Invoke-FanartTVRequest : Maximum retry attempts reached [ $RetryCount/$RetryMax ] - [ $StatusCode ] $Detail - [ $ResourceURI ]"
                }

                $WaitTime = [Math]::Min( [Math]::Pow(2, $RetryCount) + (Get-Random -Minimum 0 -Maximum 5), 60 )
                if ($RetryAfter) { $WaitTime = [Math]::Min($RetryAfter, 120) }

                Write-Warning "Invoke-FanartTVRequest : [ $StatusCode ] Retrying request [ $ResourceURI ] in [ $WaitTime ] seconds - Attempt [ $RetryCount/$RetryMax ]"
                Start-Sleep -Seconds $WaitTime

            }

        }

        return $Response

    }

    end {}

}
