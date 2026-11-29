function Add-FanartTVBaseURI {
<#
    .SYNOPSIS
        Sets the base URI for the Fanart.tv API connection

    .DESCRIPTION
        The Add-FanartTVBaseURI cmdlet sets the base URI which is used
        to construct the full URI for all API calls

        The API version is appended to the base URI. When the base URI already ends
        with an API version such as /v3.2, the version is not appended again

    .PARAMETER BaseURI
        Sets the base URI for the Fanart.tv API connection. Helpful
        if using a custom API gateway

        The URL must use https

        The default value is 'https://webservice.fanart.tv'

    .PARAMETER Version
        Sets the API version to use

        Note: Module was built and tested on v3.2 only

        The default value is 'v3.2'

    .EXAMPLE
        Add-FanartTVBaseURI

        The base URI will use https://webservice.fanart.tv/v3.2

    .EXAMPLE
        Add-FanartTVBaseURI -BaseURI 'https://gateway.celerium.org'

        The base URI will use https://gateway.celerium.org/v3.2

    .EXAMPLE
        'https://webservice.fanart.tv/v3.2' | Add-FanartTVBaseURI

        The base URI is passed in from the pipeline and will use https://webservice.fanart.tv/v3.2

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.FanartTV/site/Internal/Add-FanartTVBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Set')]
    [Alias('Set-FanartTVBaseURI')]
    Param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$BaseURI = 'https://webservice.fanart.tv',

        [Parameter(Mandatory = $false, Position = 1)]
        [AllowNull()]
        [AllowEmptyString()]
        [string]$Version = 'v3.2'
    )

    begin {}

    process {

        $ParsedUri = $null
        if (-not [System.Uri]::TryCreate($BaseURI.Trim(), [System.UriKind]::Absolute, [ref]$ParsedUri) -or $ParsedUri.Scheme -ne 'https') {
            throw "The base URI [ $BaseURI ] is not valid, it must be an absolute https url such as https://webservice.fanart.tv"
        }

        # The query string & fragment are not part of the base URI
        $NormalizedUri = ($ParsedUri.GetLeftPart([System.UriPartial]::Path)).TrimEnd('/')

        $Version = "$Version".Trim().Trim('/')

        if ($Version -and $NormalizedUri -notmatch '/v\d+(\.\d+)*$') {
            $NormalizedUri = "$NormalizedUri/$Version"
        }

        Write-Verbose "Using URI: [ $NormalizedUri ]"
        Set-Variable -Name 'FanartTVModuleBaseURI' -Value $NormalizedUri -Option ReadOnly -Scope Global -Force

    }

    end {}

}
