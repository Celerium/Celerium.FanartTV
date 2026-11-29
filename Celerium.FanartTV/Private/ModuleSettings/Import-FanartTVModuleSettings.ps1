function Import-FanartTVModuleSettings {
<#
    .SYNOPSIS
        Imports the Fanart.tv BaseURI, API, & JSON configuration information to the current session

    .DESCRIPTION
        The Import-FanartTVModuleSettings cmdlet imports the Fanart.tv BaseURI, API, & JSON configuration
        information stored in the Fanart.tv configuration file to the users current session

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.FanartTV

        When no configuration file exists the default base URI (https://webservice.fanart.tv/v3.2) is used

        The FANARTTV_BASE_URI, FANARTTV_PROJECT_KEY, & FANARTTV_PERSONAL_KEY environment variables
        are also supported and take precedence over the values stored in the configuration file

    .PARAMETER FanartTVConfigPath
        Define the location to store the Fanart.tv configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.FanartTV

    .PARAMETER FanartTVConfigFile
        Define the name of the Fanart.tv configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Import-FanartTVModuleSettings

        Validates that the configuration file created with the Export-FanartTVModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The default location of the Fanart.tv configuration file is:
            $env:USERPROFILE\Celerium.FanartTV\config.psd1

    .EXAMPLE
        Import-FanartTVModuleSettings -FanartTVConfigPath C:\Celerium.FanartTV -FanartTVConfigFile MyConfig.psd1

        Validates that the configuration file created with the Export-FanartTVModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The location of the Fanart.tv configuration file in this example is:
            C:\Celerium.FanartTV\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.FanartTV/site/Internal/Import-FanartTVModuleSettings.html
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

    begin {

        $FanartTVConfig = Join-Path -Path $FanartTVConfigPath -ChildPath $FanartTVConfigFile

        $ModuleVersion = if ($MyInvocation.MyCommand.Version) { $MyInvocation.MyCommand.Version.ToString() } else { '2.0.0' }

        switch ($PSVersionTable.PSEdition){
            'Core'      { $UserAgent = "Celerium.FanartTV/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.Platform) $($PSVersionTable.OS))" }
            'Desktop'   { $UserAgent = "Celerium.FanartTV/$ModuleVersion - WindowsPowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.BuildVersion))" }
            default     { $UserAgent = "Celerium.FanartTV/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion)" }
        }

    }

    process {

        Set-Variable -Name "FanartTVModuleUserAgent"            -Value $UserAgent -Scope Global -Force
        Set-Variable -Name "FanartTVModuleJSONConversionDepth"  -Value 100 -Scope Global -Force

        if (Test-Path -Path $FanartTVConfig) {

            try {
                $TempConfig = Import-PowerShellDataFile -Path $FanartTVConfig -ErrorAction Stop

                # The base URI is sent to the function to validate it & to strip a superfluous slash (/)
                try {
                    if ($TempConfig.FanartTVModuleBaseURI) { Add-FanartTVBaseURI -BaseURI $TempConfig.FanartTVModuleBaseURI }
                    else { Add-FanartTVBaseURI }
                }
                catch {
                    Write-Warning "The stored base URI is not valid, the default base URI is used - $($_.Exception.Message)"
                    Add-FanartTVBaseURI
                }

                if ($TempConfig.FanartTVModuleJSONConversionDepth) {
                    Set-Variable -Name "FanartTVModuleJSONConversionDepth" -Value ([int]$TempConfig.FanartTVModuleJSONConversionDepth) -Scope Global -Force
                }

                foreach ($Name in 'FanartTVModulePersonalApiKey', 'FanartTVModuleProjectApiKey') {
                    Remove-Variable -Name $Name -Scope Global -Force -ErrorAction SilentlyContinue
                    if ($TempConfig.$Name) {
                        $SecureKey = ConvertTo-SecureString $TempConfig.$Name
                        Set-Variable -Name $Name -Value $SecureKey -Option ReadOnly -Scope Global -Force
                    }
                }

                Write-Verbose "Celerium.FanartTV Module configuration loaded successfully from [ $FanartTVConfig ]"
            }
            catch {
                Write-Warning "The Celerium.FanartTV Module configuration at [ $FanartTVConfig ] could not be loaded - $($_.Exception.Message)"
            }
            finally {
                Remove-Variable -Name "TempConfig" -ErrorAction SilentlyContinue
            }

        }
        else {
            Write-Verbose "No configuration file found at [ $FanartTVConfig ] run Add-FanartTVAPIKey to get started"
            Add-FanartTVBaseURI
        }

        # Environment variables take precedence & are the recommended method for CI\CD, Linux, & macOS
        if ($env:FANARTTV_BASE_URI) {
            try { Add-FanartTVBaseURI -BaseURI $env:FANARTTV_BASE_URI }
            catch { Write-Warning "The FANARTTV_BASE_URI environment variable is not valid - $($_.Exception.Message)" }
        }

        if ($env:FANARTTV_PROJECT_KEY -or $env:FANARTTV_PERSONAL_KEY) {
            Add-FanartTVAPIKey -PersonalKey $env:FANARTTV_PERSONAL_KEY -ProjectKey $env:FANARTTV_PROJECT_KEY
        }

    }

    end {}

}
