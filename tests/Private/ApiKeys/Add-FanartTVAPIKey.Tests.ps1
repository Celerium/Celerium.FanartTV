<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Add-FanartTVAPIKey.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Add-FanartTVAPIKey, Get-FanartTVAPIKey, Remove-FanartTVAPIKey, & Test-FanartTVAPIKey functions

.DESCRIPTION
    Pester tests for the API key functions

    The checks of the 1.x Get-FanartTVAPIKey.Tests.ps1 & Remove-FanartTVAPIKey.Tests.ps1 files are part of this file

    No real API calls are made, Invoke-WebRequest is mocked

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
    Add-FakeHttpException
}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
}

Describe "Testing the API key functions with [ $PesterTestName ]" -Tag @('apiKeys') {

    BeforeEach {
        Remove-FanartTVAPIKey -WarningAction SilentlyContinue
    }

    Context "[ Add-FanartTVAPIKey ] testing function" {

        It "Should have an alias of [ Set-FanartTVAPIKey ]" {
            Get-Alias -Name Set-FanartTVAPIKey | Should -Not -BeNullOrEmpty
        }

        It "Stores both keys as a SecureString" {
            Add-FanartTVAPIKey -PersonalKey 'personal123' -ProjectKey 'project123'
            $Key = Get-FanartTVAPIKey
            $Key.PersonalKey | Should -BeOfType [System.Security.SecureString]
            $Key.ProjectKey | Should -BeOfType [System.Security.SecureString]
        }

        It "Stores only the project key" {
            Add-FanartTVAPIKey -ProjectKey 'project123'
            $Key = Get-FanartTVAPIKey -AsPlainText
            $Key.ProjectKey | Should -BeExactly 'project123'
            $Key.PersonalKey | Should -BeNullOrEmpty
        }

        It "Stores only the personal key" {
            Add-FanartTVAPIKey -PersonalKey 'personal123'
            $Key = Get-FanartTVAPIKey -AsPlainText
            $Key.PersonalKey | Should -BeExactly 'personal123'
            $Key.ProjectKey | Should -BeNullOrEmpty
        }

        It "Accepts the keys by position, personal key first" {
            Add-FanartTVAPIKey 'personal123' 'project123'
            $Key = Get-FanartTVAPIKey -AsPlainText
            $Key.PersonalKey | Should -Be 'personal123'
            $Key.ProjectKey | Should -Be 'project123'
        }

        It "Accepts the project key from the pipeline" {
            'project123' | Add-FanartTVAPIKey
            $Key = Get-FanartTVAPIKey -AsPlainText
            $Key.ProjectKey | Should -Be 'project123'
            $Key.PersonalKey | Should -BeNullOrEmpty
        }

        It "Accepts the Fanart.tv key names as aliases" {
            Add-FanartTVAPIKey -ClientKey 'personal123' -ApiKey 'project123'
            $Key = Get-FanartTVAPIKey -AsPlainText
            $Key.PersonalKey | Should -Be 'personal123'
            $Key.ProjectKey | Should -Be 'project123'
        }

        It "Accepts SecureString keys" {
            $Personal   = ConvertTo-SecureString 'secure-personal' -AsPlainText -Force
            $Project    = ConvertTo-SecureString 'secure-project' -AsPlainText -Force
            Add-FanartTVAPIKey -PersonalKeySecureString $Personal -ProjectKeySecureString $Project
            $Key = Get-FanartTVAPIKey -AsPlainText
            $Key.PersonalKey | Should -Be 'secure-personal'
            $Key.ProjectKey | Should -Be 'secure-project'
        }

        It "Prompts for the personal key when no key is provided" {
            Mock Read-Host -ModuleName $ModuleName { ConvertTo-SecureString 'prompted' -AsPlainText -Force }
            Add-FanartTVAPIKey
            (Get-FanartTVAPIKey -AsPlainText).PersonalKey | Should -Be 'prompted'
            Should -Invoke Read-Host -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Throws when the prompt is left empty" {
            Mock Read-Host -ModuleName $ModuleName { [System.Security.SecureString]::new() }
            { Add-FanartTVAPIKey } | Should -Throw '*No API key*'
            Get-FanartTVAPIKey -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Replaces existing keys, a key that is not defined is removed" {
            Add-FanartTVAPIKey -PersonalKey 'personal1' -ProjectKey 'project1'
            Add-FanartTVAPIKey -ProjectKey 'project2'
            $Key = Get-FanartTVAPIKey -AsPlainText
            $Key.ProjectKey | Should -Be 'project2'
            $Key.PersonalKey | Should -BeNullOrEmpty
        }

    }

    Context "[ Get-FanartTVAPIKey ] testing function" {

        It "Warns when no keys are set" {
            Get-FanartTVAPIKey -WarningVariable KeyWarning -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            $KeyWarning | Should -Not -BeNullOrEmpty
        }

        It "Returns plain text with -AsPlainText" {
            Add-FanartTVAPIKey -PersonalKey 'personal123' -ProjectKey 'project123'
            $Key = Get-FanartTVAPIKey -AsPlainText
            $Key.PersonalKey | Should -BeExactly 'personal123'
            $Key.ProjectKey | Should -BeExactly 'project123'
        }

    }

    Context "[ Remove-FanartTVAPIKey ] testing function" {

        It "Removes both keys" {
            Add-FanartTVAPIKey -PersonalKey 'personal123' -ProjectKey 'project123'
            Remove-FanartTVAPIKey
            Get-FanartTVAPIKey -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            Get-Variable -Name FanartTVModulePersonalApiKey -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
            Get-Variable -Name FanartTVModuleProjectApiKey -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Removes a single key without an error" {
            Add-FanartTVAPIKey -ProjectKey 'project123'
            { Remove-FanartTVAPIKey -ErrorAction Stop } | Should -Not -Throw
            Get-FanartTVAPIKey -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Warns when there is nothing to remove" {
            Remove-FanartTVAPIKey -WarningVariable RemoveWarning -WarningAction SilentlyContinue
            $RemoveWarning | Should -Not -BeNullOrEmpty
        }

        It "Honors -WhatIf" {
            Add-FanartTVAPIKey -ProjectKey 'project123'
            Remove-FanartTVAPIKey -WhatIf
            (Get-FanartTVAPIKey -AsPlainText).ProjectKey | Should -Be 'project123'
        }

    }

    Context "[ Test-FanartTVAPIKey ] testing function" {

        BeforeEach {
            Add-FanartTVBaseURI -BaseURI 'https://api.example.org'
        }

        It "Writes an error when the API keys are not set" {
            Test-FanartTVAPIKey -ErrorVariable TestError -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
            $TestError | Should -Not -BeNullOrEmpty
        }

        It "Returns the status code of a successful request" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { [PSCustomObject]@{ StatusCode = 200; StatusDescription = 'OK' } }
            Add-FanartTVAPIKey -PersonalKey 'personal123' -ProjectKey 'project123'

            $Result = Test-FanartTVAPIKey
            $Result.StatusCode | Should -Be 200
            $Result.URI | Should -Be 'https://api.example.org/v3.2/movies/550'

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'GET' -and $Headers['api-key'] -eq 'project123' -and $Headers['client-key'] -eq 'personal123'
            }
        }

        It "Returns the status code of a failed request" {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('Unauthorized')
                $Ex.Response = [PSCustomObject]@{ StatusCode = 401; StatusDescription = 'Unauthorized'; ReasonPhrase = 'Unauthorized' }
                throw $Ex
            }
            Add-FanartTVAPIKey -ProjectKey 'invalid'

            (Test-FanartTVAPIKey).StatusCode | Should -Be 401
        }

    }

}
