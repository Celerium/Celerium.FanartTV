<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Export-FanartTVModuleSettings.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Export, Get, Import, Initialize, & Remove-FanartTVModuleSettings functions

.DESCRIPTION
    Pester tests for the Export, Get, Import, Initialize, & Remove-FanartTVModuleSettings functions

    The checks of the 1.x Get, Import, Initialize, & Remove-FanartTVModuleSettings.Tests.ps1 files are part of this file

    The configuration is always exported to a unique temporary folder, the configuration of the user is never touched

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.LINK
    https://celerium.org

#>

#Requires -Version 5.1
#Requires -Modules @{ ModuleName='Pester'; ModuleVersion='6.0.0' }

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.FanartTV',

    [Parameter(Mandatory=$true)]
    [ValidateNotNullOrEmpty()]
    [string]$Version,

    [Parameter(Mandatory=$true)]
    [ValidateSet('built','notBuilt')]
    [string]$BuildTarget
)

BeforeAll {
    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

    $ExportPath = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath "Celerium.FanartTV_Test_$([guid]::NewGuid().ToString('N'))"
}

AfterAll {
    if (Test-Path -Path $ExportPath) { Remove-Item -Path $ExportPath -Recurse -Force }
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $IsWindowsPlatform = ($PSEdition -eq 'Desktop' -or $IsWindows)
}

Describe "Testing the module settings functions with [ $PesterTestName ]" -Tag @('moduleSettings') {

    BeforeEach {
        Remove-FanartTVAPIKey -WarningAction SilentlyContinue
        Remove-FanartTVBaseURI -WarningAction SilentlyContinue
        if (Test-Path -Path $ExportPath) { Remove-Item -Path $ExportPath -Recurse -Force }

        Mock ConvertFrom-SecureString -ModuleName $ModuleName { 'ENCRYPTEDVALUE' }
        Mock ConvertTo-SecureString -ModuleName $ModuleName { Microsoft.PowerShell.Security\ConvertTo-SecureString @PesterBoundParameters }
        Mock ConvertTo-SecureString -ModuleName $ModuleName -ParameterFilter { -not $AsPlainText } {
            Microsoft.PowerShell.Security\ConvertTo-SecureString -String 'restored-token' -AsPlainText -Force
        }
    }

    Context "[ Export-FanartTVModuleSettings ] testing function" {

        It "Throws when the API keys are not set" {
            Add-FanartTVBaseURI
            { Export-FanartTVModuleSettings -FanartTVConfigPath $ExportPath -WarningAction SilentlyContinue } | Should -Throw '*not set*'
            Test-Path -Path $ExportPath | Should -BeFalse
        }

        It "Throws when the base uri is not set" {
            Add-FanartTVAPIKey -ProjectKey 'project123'
            { Export-FanartTVModuleSettings -FanartTVConfigPath $ExportPath -WarningAction SilentlyContinue } | Should -Throw '*FanartTVModuleBaseURI*'
        }

        It "Should export successfully" {
            Add-FanartTVBaseURI
            Add-FanartTVAPIKey -PersonalKey 'personal123' -ProjectKey 'project123'
            Export-FanartTVModuleSettings -FanartTVConfigPath $ExportPath -WarningAction SilentlyContinue
            Join-Path -Path $ExportPath -ChildPath 'config.psd1' | Should -Exist
        }

        It "Configuration directory should be hidden on Windows" -Skip:(-not $IsWindowsPlatform) {
            Add-FanartTVBaseURI
            Add-FanartTVAPIKey -ProjectKey 'project123'
            Export-FanartTVModuleSettings -FanartTVConfigPath $ExportPath -WarningAction SilentlyContinue
            (Get-Item -Path $ExportPath -Force).Attributes | Should -BeLike '*Hidden*'
        }

        It "Configuration file should contain required values & no plain text keys" {
            Add-FanartTVBaseURI -BaseURI 'https://api.example.org'
            Add-FanartTVAPIKey -PersonalKey 'plain-personal' -ProjectKey 'plain-project'
            Export-FanartTVModuleSettings -FanartTVConfigPath $ExportPath -WarningAction SilentlyContinue

            $ConfigFile = Import-PowerShellDataFile -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1')
            $ConfigFile.FanartTVModuleBaseURI               | Should -Be 'https://api.example.org/v3.2'
            $ConfigFile.FanartTVModulePersonalApiKey        | Should -Be 'ENCRYPTEDVALUE'
            $ConfigFile.FanartTVModuleProjectApiKey         | Should -Be 'ENCRYPTEDVALUE'
            $ConfigFile.FanartTVModuleJSONConversionDepth   | Should -Not -BeNullOrEmpty

            Get-Content -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1') -Raw | Should -Not -Match 'plain-personal|plain-project'
        }

        It "Exports an empty value for a key that is not set" {
            Add-FanartTVBaseURI
            Add-FanartTVAPIKey -ProjectKey 'project123'
            Export-FanartTVModuleSettings -FanartTVConfigPath $ExportPath -WarningAction SilentlyContinue

            $ConfigFile = Import-PowerShellDataFile -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1')
            $ConfigFile.FanartTVModulePersonalApiKey    | Should -BeNullOrEmpty
            $ConfigFile.FanartTVModuleProjectApiKey     | Should -Be 'ENCRYPTEDVALUE'
        }

        It "Uses a custom configuration file name" {
            Add-FanartTVBaseURI
            Add-FanartTVAPIKey -ProjectKey 'project123'
            Export-FanartTVModuleSettings -FanartTVConfigPath $ExportPath -FanartTVConfigFile 'MyConfig.psd1' -WarningAction SilentlyContinue
            Join-Path -Path $ExportPath -ChildPath 'MyConfig.psd1' | Should -Exist
        }

    }

    Context "[ Get-FanartTVModuleSettings ] testing function" {

        It "Returns nothing when there is no configuration file" {
            Get-FanartTVModuleSettings -FanartTVConfigPath $ExportPath | Should -BeNullOrEmpty
        }

        It "Configuration file should contain required values" {
            Add-FanartTVBaseURI
            Add-FanartTVAPIKey -PersonalKey 'personal123' -ProjectKey 'project123'
            Export-FanartTVModuleSettings -FanartTVConfigPath $ExportPath -WarningAction SilentlyContinue

            $Settings = Get-FanartTVModuleSettings -FanartTVConfigPath $ExportPath
            $Settings.FanartTVModuleBaseURI             | Should -Be 'https://webservice.fanart.tv/v3.2'
            $Settings.FanartTVModulePersonalApiKey      | Should -Not -BeNullOrEmpty
            $Settings.FanartTVModuleProjectApiKey       | Should -Not -BeNullOrEmpty
            $Settings.FanartTVModuleJSONConversionDepth | Should -Not -BeNullOrEmpty
        }

        It "Accepts the parameter names of the 1.x module versions" {
            { Get-FanartTVModuleSettings -FanartTVConfPath $ExportPath -FanartTVConfFile 'config.psd1' } | Should -Not -Throw
        }

    }

    Context "[ Import-FanartTVModuleSettings ] testing function" {

        It "No configuration should populate baseline variables" {
            Import-FanartTVModuleSettings -FanartTVConfigPath $ExportPath
            Get-FanartTVBaseURI | Should -Be 'https://webservice.fanart.tv/v3.2'
            $FanartTVModuleUserAgent | Should -Match '^Celerium.FanartTV/'
            $FanartTVModuleJSONConversionDepth | Should -Be 100
        }

        It "Saved configuration session should contain required variables" {
            Add-FanartTVBaseURI -BaseURI 'https://api.example.org'
            Add-FanartTVAPIKey -PersonalKey 'personal123' -ProjectKey 'project123'
            Export-FanartTVModuleSettings -FanartTVConfigPath $ExportPath -WarningAction SilentlyContinue

            Remove-FanartTVAPIKey
            Remove-FanartTVBaseURI
            Import-FanartTVModuleSettings -FanartTVConfigPath $ExportPath

            Get-FanartTVBaseURI | Should -Be 'https://api.example.org/v3.2'
            $Key = Get-FanartTVAPIKey -AsPlainText
            $Key.PersonalKey | Should -Be 'restored-token'
            $Key.ProjectKey | Should -Be 'restored-token'
        }

        It "Saved configuration session should NOT contain temp variables" {
            Add-FanartTVBaseURI
            Add-FanartTVAPIKey -ProjectKey 'project123'
            Export-FanartTVModuleSettings -FanartTVConfigPath $ExportPath -WarningAction SilentlyContinue

            Import-FanartTVModuleSettings -FanartTVConfigPath $ExportPath
            Get-Variable -Name TempConfig -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Imports a 1.x configuration file without adding the API version twice" {
            New-Item -Path $ExportPath -ItemType Directory -Force > $null
            $LegacyConfig = @(
                '    @{'
                "        FanartTVModuleBaseURI             = 'https://webservice.fanart.tv/v3.2'"
                "        FanartTVModulePersonalApiKey      = ''"
                "        FanartTVModuleProjectApiKey       = 'ENCRYPTED'"
                "        FanartTVModuleJSONConversionDepth = '100'"
                "        FanartTVModuleUserAgent           = 'Celerium.FanartTV/1.0.0'"
                '    }'
            )
            Set-Content -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1') -Value $LegacyConfig

            Import-FanartTVModuleSettings -FanartTVConfigPath $ExportPath

            Get-FanartTVBaseURI | Should -Be 'https://webservice.fanart.tv/v3.2'
            $Key = Get-FanartTVAPIKey -AsPlainText
            $Key.ProjectKey | Should -Be 'restored-token'
            $Key.PersonalKey | Should -BeNullOrEmpty
            $FanartTVModuleUserAgent | Should -Not -Be 'Celerium.FanartTV/1.0.0'
        }

        It "Warns instead of failing when the configuration file is corrupt" {
            New-Item -Path $ExportPath -ItemType Directory -Force > $null
            Set-Content -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1') -Value 'this is not a data file'
            Import-FanartTVModuleSettings -FanartTVConfigPath $ExportPath -WarningVariable ImportWarning -WarningAction SilentlyContinue
            $ImportWarning | Should -Not -BeNullOrEmpty
        }

        It "Uses the environment variables" {
            $Saved = @{}
            foreach ($Name in 'FANARTTV_BASE_URI', 'FANARTTV_PROJECT_KEY', 'FANARTTV_PERSONAL_KEY') { $Saved[$Name] = [Environment]::GetEnvironmentVariable($Name) }
            try {
                $env:FANARTTV_BASE_URI      = 'https://env.example.org/'
                $env:FANARTTV_PROJECT_KEY   = 'env-project'
                $env:FANARTTV_PERSONAL_KEY  = 'env-personal'
                Import-FanartTVModuleSettings -FanartTVConfigPath $ExportPath

                Get-FanartTVBaseURI | Should -Be 'https://env.example.org/v3.2'
                $Key = Get-FanartTVAPIKey -AsPlainText
                $Key.ProjectKey | Should -Be 'env-project'
                $Key.PersonalKey | Should -Be 'env-personal'
            }
            finally { foreach ($Name in $Saved.Keys) { [Environment]::SetEnvironmentVariable($Name, $Saved[$Name]) } }
        }

        It "Uses only the project key environment variable" {
            $Saved = @{}
            foreach ($Name in 'FANARTTV_PROJECT_KEY', 'FANARTTV_PERSONAL_KEY') { $Saved[$Name] = [Environment]::GetEnvironmentVariable($Name) }
            try {
                $env:FANARTTV_PROJECT_KEY   = 'env-project'
                $env:FANARTTV_PERSONAL_KEY  = $null
                Import-FanartTVModuleSettings -FanartTVConfigPath $ExportPath

                $Key = Get-FanartTVAPIKey -AsPlainText
                $Key.ProjectKey | Should -Be 'env-project'
                $Key.PersonalKey | Should -BeNullOrEmpty
            }
            finally { foreach ($Name in $Saved.Keys) { [Environment]::SetEnvironmentVariable($Name, $Saved[$Name]) } }
        }

        It "Warns when the base uri environment variable is not valid" {
            $SavedBase = $env:FANARTTV_BASE_URI
            try {
                $env:FANARTTV_BASE_URI = 'http://insecure.example.org'
                Import-FanartTVModuleSettings -FanartTVConfigPath $ExportPath -WarningVariable EnvWarning -WarningAction SilentlyContinue
                $EnvWarning | Should -Not -BeNullOrEmpty
                Get-FanartTVBaseURI | Should -Be 'https://webservice.fanart.tv/v3.2'
            }
            finally { $env:FANARTTV_BASE_URI = $SavedBase }
        }

        It "Accepts the parameter names of the 1.x module versions" {
            { Import-FanartTVModuleSettings -FanartTVConfPath $ExportPath -FanartTVConfFile 'config.psd1' } | Should -Not -Throw
        }

    }

    Context "[ Initialize-FanartTVModuleSettings ] testing the module import" {

        It "When imported WITHOUT a saved configuration baseline variables should exist" {
            # Import-TestModule imports the module & then the settings from an empty folder
            Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
            Get-FanartTVBaseURI | Should -Be 'https://webservice.fanart.tv/v3.2'
            $FanartTVModuleUserAgent | Should -Match '^Celerium.FanartTV/'
            $FanartTVModuleJSONConversionDepth | Should -Be 100
            Get-FanartTVAPIKey -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "When imported WITH a saved configuration baseline variables should exist" {
            Add-FanartTVBaseURI -BaseURI 'https://api.example.org'
            Add-FanartTVAPIKey -ProjectKey 'project123'
            Export-FanartTVModuleSettings -FanartTVConfigPath $ExportPath -WarningAction SilentlyContinue
            Remove-FanartTVAPIKey

            Import-FanartTVModuleSettings -FanartTVConfigPath $ExportPath

            Get-FanartTVBaseURI | Should -Be 'https://api.example.org/v3.2'
            $FanartTVModuleUserAgent | Should -Match '^Celerium.FanartTV/'
            $FanartTVModuleJSONConversionDepth | Should -Be 100
            (Get-FanartTVAPIKey -AsPlainText).ProjectKey | Should -Not -BeNullOrEmpty
        }

    }

    Context "[ Remove-FanartTVModuleSettings ] testing function" {

        It "No configuration should throw a warning" {
            Remove-FanartTVModuleSettings -FanartTVConfigPath $ExportPath -WarningVariable RemoveWarning -WarningAction SilentlyContinue
            $RemoveWarning | Should -Not -BeNullOrEmpty
        }

        It "Honors -WhatIf" {
            New-Item -Path $ExportPath -ItemType Directory -Force > $null
            Remove-FanartTVModuleSettings -FanartTVConfigPath $ExportPath -WhatIf
            Test-Path -Path $ExportPath | Should -BeTrue
        }

        It "Does not remove the folder or call the variable removal functions with -WhatIf & -AndVariables" {
            $WhatIfPath = Join-Path -Path $TestDrive -ChildPath 'WhatIfSettings'
            New-Item -Path $WhatIfPath -ItemType Directory -Force > $null
            Mock Remove-FanartTVAPIKey -ModuleName $ModuleName { }
            Mock Remove-FanartTVBaseURI -ModuleName $ModuleName { }

            Remove-FanartTVModuleSettings -FanartTVConfigPath $WhatIfPath -AndVariables -WhatIf *> $null

            $WhatIfPath | Should -Exist
            Should -Invoke Remove-FanartTVAPIKey -ModuleName $ModuleName -Times 0 -Exactly
            Should -Invoke Remove-FanartTVBaseURI -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Removes the folder & calls the variable removal functions with -AndVariables" {
            $RemovePath = Join-Path -Path $TestDrive -ChildPath 'RemoveSettings'
            New-Item -Path $RemovePath -ItemType Directory -Force > $null
            Mock Remove-FanartTVAPIKey -ModuleName $ModuleName { }
            Mock Remove-FanartTVBaseURI -ModuleName $ModuleName { }

            Remove-FanartTVModuleSettings -FanartTVConfigPath $RemovePath -AndVariables | Out-Null

            $RemovePath | Should -Not -Exist
            Should -Invoke Remove-FanartTVAPIKey -ModuleName $ModuleName -Times 1 -Exactly
            Should -Invoke Remove-FanartTVBaseURI -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Saved configuration should be removed" {
            New-Item -Path $ExportPath -ItemType Directory -Force > $null
            Remove-FanartTVModuleSettings -FanartTVConfigPath $ExportPath | Out-Null
            Test-Path -Path $ExportPath | Should -BeFalse
        }

        It "Saved configuration & variables should be removed" {
            Add-FanartTVBaseURI
            Add-FanartTVAPIKey -ProjectKey 'project123'
            New-Item -Path $ExportPath -ItemType Directory -Force > $null

            Remove-FanartTVModuleSettings -FanartTVConfigPath $ExportPath -AndVariables | Out-Null

            Test-Path -Path $ExportPath | Should -BeFalse
            Get-FanartTVBaseURI -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            Get-FanartTVAPIKey -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

    }

}

Describe "Testing the module settings round trip using the Windows Data Protection API with [ $PesterTestName ]" -Tag @('moduleSettings') -Skip:(-not $IsWindowsPlatform) {

    BeforeEach {
        Remove-FanartTVAPIKey -WarningAction SilentlyContinue
        Remove-FanartTVBaseURI -WarningAction SilentlyContinue
        if (Test-Path -Path $ExportPath) { Remove-Item -Path $ExportPath -Recurse -Force }
    }

    It "Encrypts & restores the API keys without mocks" {
        Add-FanartTVBaseURI -BaseURI 'https://api.example.org'
        Add-FanartTVAPIKey -PersonalKey 'dpapi-personal' -ProjectKey 'dpapi-project'

        Export-FanartTVModuleSettings -FanartTVConfigPath $ExportPath -WarningAction SilentlyContinue
        Get-Content -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1') -Raw | Should -Not -Match 'dpapi-'

        Remove-FanartTVAPIKey
        Remove-FanartTVBaseURI
        Import-FanartTVModuleSettings -FanartTVConfigPath $ExportPath

        $Key = Get-FanartTVAPIKey -AsPlainText
        $Key.PersonalKey | Should -Be 'dpapi-personal'
        $Key.ProjectKey | Should -Be 'dpapi-project'
        Get-FanartTVBaseURI | Should -Be 'https://api.example.org/v3.2'
    }

}
