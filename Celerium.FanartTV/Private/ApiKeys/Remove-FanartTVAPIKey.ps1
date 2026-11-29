function Remove-FanartTVAPIKey {
<#
    .SYNOPSIS
        Removes the Fanart.tv API keys

    .DESCRIPTION
        The Remove-FanartTVAPIKey cmdlet removes the Fanart.tv personal & project
        API keys from the global variables

    .EXAMPLE
        Remove-FanartTVAPIKey

        Removes the Fanart.tv API key global variables

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.FanartTV/site/Internal/Remove-FanartTVAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    Param ()

    begin {}

    process {

        if ([bool]$FanartTVModulePersonalApiKey -or [bool]$FanartTVModuleProjectApiKey) {
            if ($PSCmdlet.ShouldProcess('FanartTVModulePersonalApiKey, FanartTVModuleProjectApiKey')) {
                Remove-Variable -Name 'FanartTVModulePersonalApiKey' -Scope Global -Force -ErrorAction SilentlyContinue
                Remove-Variable -Name 'FanartTVModuleProjectApiKey' -Scope Global -Force -ErrorAction SilentlyContinue
            }
        }
        else { Write-Warning "The Fanart.tv API keys are not set. Nothing to remove" }

    }

    end {}

}
