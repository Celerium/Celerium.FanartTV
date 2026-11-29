function Test-FanartTVAPIKey {
<#
    .SYNOPSIS
        Test the Fanart.tv API keys

    .DESCRIPTION
        The Test-FanartTVAPIKey cmdlet tests the base URI & API keys that
        are defined by the Add-FanartTVBaseURI & Add-FanartTVAPIKey cmdlets

        Helpful when needing to validate general functionality or when using
        RMM deployment tools

        The test makes a single GET request for the images of one movie
        (TMDB ID 550, Fight Club)

        A 200 status code means the base URI & API keys are valid. A 401 status code means
        the API keys were not accepted

    .PARAMETER BaseURI
        Define the base URI for the Fanart.tv API connection
        using Fanart.tv's URI or a custom URI

        By default the value used is the one defined by the
        Add-FanartTVBaseURI function

    .EXAMPLE
        Test-FanartTVAPIKey

        Tests the base URI & API keys that are defined by the
        Add-FanartTVBaseURI & Add-FanartTVAPIKey cmdlets

    .EXAMPLE
        Test-FanartTVAPIKey -BaseURI https://myapi.gateway.celerium.org/v3.2

        Tests the defined base URI & the API keys that were defined by
        the Add-FanartTVAPIKey cmdlet

        The full test uri in this example is:
            https://myapi.gateway.celerium.org/v3.2/movies/550

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.FanartTV/site/Internal/Test-FanartTVAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Test')]
    Param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$BaseURI = $FanartTVModuleBaseURI
    )

    begin { $ResourceUri = '/movies/550' }

    process {

        $ApiKeys = Get-FanartTVAPIKey -AsPlainText -WarningAction SilentlyContinue

        if ([bool]$BaseURI -eq $false -or [bool]$ApiKeys -eq $false) {
            Write-Error "The BaseURI and or API keys are not set. Please run the Add-FanartTVAPIKey & Add-FanartTVBaseURI cmdlets before running this function"
            return
        }

        $TargetUri = $BaseURI.TrimEnd('/') + $ResourceUri
        Write-Verbose "Testing API keys against [ $TargetUri ]"

        # Windows PowerShell does not always negotiate TLS 1.2 by default
        if ($PSEdition -eq 'Desktop') {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        }

        try {

            $Headers = @{ 'Accept' = 'application/json' }
            if ($ApiKeys.ProjectKey)    { $Headers['api-key']       = $ApiKeys.ProjectKey }
            if ($ApiKeys.PersonalKey)   { $Headers['client-key']    = $ApiKeys.PersonalKey }

            $Parameters = @{
                'Method'            = 'GET'
                'Uri'               = $TargetUri
                'Headers'           = $Headers
                'UserAgent'         = $FanartTVModuleUserAgent
                'UseBasicParsing'   = $true
            }

            $RestOutput = Invoke-WebRequest @Parameters -ErrorAction Stop

        }
        catch {

            # Windows PowerShell exposes StatusDescription, PowerShell Core exposes ReasonPhrase
            $Description = if ($PSEdition -eq 'Desktop') { $_.Exception.Response.StatusDescription } else { $_.Exception.Response.ReasonPhrase }

            [PSCustomObject]@{
                Method              = 'GET'
                StatusCode          = [int]$_.Exception.Response.StatusCode
                StatusDescription   = $Description
                Message             = $_.Exception.Message
                URI                 = $TargetUri
            }

        }
        finally {
            $Headers    = $null
            $ApiKeys    = $null
        }

        if ($RestOutput) {

            [PSCustomObject]@{
                StatusCode          = [int]$RestOutput.StatusCode
                StatusDescription   = $RestOutput.StatusDescription
                URI                 = $TargetUri
            }

        }

    }

    end {}

}
