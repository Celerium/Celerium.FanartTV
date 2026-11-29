function Get-FanartTVAPIKey {
<#
    .SYNOPSIS
        Gets the Fanart.tv API keys

    .DESCRIPTION
        The Get-FanartTVAPIKey cmdlet gets the Fanart.tv personal & project API keys
        from the global variables and returns them as an object

        By default the keys are returned as a SecureString, a key that is not set is $null

    .PARAMETER AsPlainText
        Decrypt and return the API keys in plain text

    .EXAMPLE
        Get-FanartTVAPIKey

        Gets the API keys and returns them as an object with the
        keys as a SecureString

    .EXAMPLE
        Get-FanartTVAPIKey -AsPlainText

        Gets and decrypts the API keys from the global variables and
        returns them as an object with the keys as plain text

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.FanartTV/site/Internal/Get-FanartTVAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter(Mandatory = $false)]
        [switch]$AsPlainText
    )

    begin {}

    process {

        try {

            if ($FanartTVModulePersonalApiKey -or $FanartTVModuleProjectApiKey) {

                if ($AsPlainText) {

                    if ($FanartTVModulePersonalApiKey) {
                        $PersonalBSTR       = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($FanartTVModulePersonalApiKey)
                        $DecryptedPersonal  = [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($PersonalBSTR)
                    }

                    if ($FanartTVModuleProjectApiKey) {
                        $ProjectBSTR        = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($FanartTVModuleProjectApiKey)
                        $DecryptedProject   = [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($ProjectBSTR)
                    }

                    [PSCustomObject]@{
                        PersonalKey = $DecryptedPersonal
                        ProjectKey  = $DecryptedProject
                    }

                }
                else {
                    [PSCustomObject]@{
                        PersonalKey = $FanartTVModulePersonalApiKey
                        ProjectKey  = $FanartTVModuleProjectApiKey
                    }
                }

            }
            else { Write-Warning "The Fanart.tv API keys are not set. Run Add-FanartTVAPIKey to set the API keys" }

        }
        catch {
            Write-Error $_
        }
        finally {
            if ($PersonalBSTR)  { [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($PersonalBSTR) }
            if ($ProjectBSTR)   { [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ProjectBSTR) }
        }

    }

    end {}

}
