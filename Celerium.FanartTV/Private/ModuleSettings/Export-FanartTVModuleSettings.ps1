function Export-FanartTVModuleSettings {
<#
    .SYNOPSIS
        Exports the Fanart.tv BaseURI, API, & JSON configuration information to file

    .DESCRIPTION
        The Export-FanartTVModuleSettings cmdlet exports the Fanart.tv BaseURI, API, & JSON configuration information to file

        Making use of PowerShell's System.Security.SecureString type, exporting module settings encrypts your API keys in a format
        that can only be unencrypted with the your Windows account as this encryption is tied to your user principal
        This means that you cannot copy your configuration file to another computer or user account and expect it to work

        On Linux & macOS the SecureString is NOT encrypted, it is recommended to use the FANARTTV_BASE_URI,
        FANARTTV_PROJECT_KEY, & FANARTTV_PERSONAL_KEY environment variables or a secret store instead

    .PARAMETER FanartTVConfigPath
        Define the location to store the Fanart.tv configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.FanartTV

    .PARAMETER FanartTVConfigFile
        Define the name of the Fanart.tv configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Export-FanartTVModuleSettings

        Validates that the BaseURI, API keys, and JSON depth are set then exports their values
        to the current user's Fanart.tv configuration file located at:
            $env:USERPROFILE\Celerium.FanartTV\config.psd1

    .EXAMPLE
        Export-FanartTVModuleSettings -FanartTVConfigPath C:\Celerium.FanartTV -FanartTVConfigFile MyConfig.psd1

        Validates that the BaseURI, API keys, and JSON depth are set then exports their values
        to the current user's Fanart.tv configuration file located at:
            C:\Celerium.FanartTV\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.FanartTV/site/Internal/Export-FanartTVModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Set')]
    Param (
        [Parameter()]
        [Alias('FanartTVConfPath')]
        [string]$FanartTVConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.FanartTV"}else{".Celerium.FanartTV"}) ),

        [Parameter()]
        [Alias('FanartTVConfFile')]
        [string]$FanartTVConfigFile = 'config.psd1'
    )

    begin {}

    process {

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            Write-Verbose "Secrets are stored using the Windows Data Protection API (DPAPI)"
        }
        else {
            Write-Warning "DPAPI provides user context encryption in Windows but NOT in other operating systems like Linux or UNIX. It is recommended to use the FANARTTV_BASE_URI, FANARTTV_PROJECT_KEY, & FANARTTV_PERSONAL_KEY environment variables or a more secure & cross-platform storage method"
        }

        $FanartTVConfig = Join-Path -Path $FanartTVConfigPath -ChildPath $FanartTVConfigFile

        $MissingVariables = foreach ($GlobalVariable in 'FanartTVModuleBaseURI', 'FanartTVModuleJSONConversionDepth') {
            if (-not (Get-Variable -Name $GlobalVariable -ErrorAction SilentlyContinue)) { $GlobalVariable }
        }
        if (-not $FanartTVModulePersonalApiKey -and -not $FanartTVModuleProjectApiKey) {
            $MissingVariables = @($MissingVariables) + 'FanartTVModulePersonalApiKey or FanartTVModuleProjectApiKey'
        }

        if ($MissingVariables) {
            throw "Failed to export Fanart.tv Module settings, the required module variables [ $($MissingVariables -join ', ') ] are not set"
        }

        $SecurePersonalString   = if ($FanartTVModulePersonalApiKey) { $FanartTVModulePersonalApiKey | ConvertFrom-SecureString } else { '' }
        $SecureProjectString    = if ($FanartTVModuleProjectApiKey)  { $FanartTVModuleProjectApiKey | ConvertFrom-SecureString }  else { '' }

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            New-Item -Path $FanartTVConfigPath -ItemType Directory -Force | ForEach-Object { $_.Attributes = $_.Attributes -bor "Hidden" }
        }
        else {
            New-Item -Path $FanartTVConfigPath -ItemType Directory -Force > $null
        }

@"
@{
    FanartTVModuleBaseURI             = '$($FanartTVModuleBaseURI -replace "'","''")'
    FanartTVModulePersonalApiKey      = '$SecurePersonalString'
    FanartTVModuleProjectApiKey       = '$SecureProjectString'
    FanartTVModuleJSONConversionDepth = '$FanartTVModuleJSONConversionDepth'
}
"@ | Out-File -FilePath $FanartTVConfig -Force

    }

    end {}

}
