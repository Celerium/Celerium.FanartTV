<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Add-FanartTVBaseURI.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Add-FanartTVBaseURI, Get-FanartTVBaseURI, & Remove-FanartTVBaseURI functions

.DESCRIPTION
    Pester tests for the Add-FanartTVBaseURI, Get-FanartTVBaseURI, & Remove-FanartTVBaseURI functions

    The checks of the 1.x Get-FanartTVBaseURI.Tests.ps1 & Remove-FanartTVBaseURI.Tests.ps1 files are part of this file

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
}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
}

Describe "Testing the base uri functions with [ $PesterTestName ]" -Tag @('baseUri') {

    BeforeEach {
        Remove-FanartTVBaseURI -WarningAction SilentlyContinue
    }

    Context "[ Add-FanartTVBaseURI ] testing function" {

        It "Should have an alias of [ Set-FanartTVBaseURI ]" {
            Get-Alias -Name Set-FanartTVBaseURI | Should -Not -BeNullOrEmpty
        }

        It "Uses https://webservice.fanart.tv/v3.2 by default" {
            Add-FanartTVBaseURI
            Get-FanartTVBaseURI | Should -Be 'https://webservice.fanart.tv/v3.2'
        }

        It "With parameter -BaseURI <value> should return what was inputted plus the API version" {
            Add-FanartTVBaseURI -BaseURI 'https://api.example.org'
            Get-FanartTVBaseURI | Should -Be 'https://api.example.org/v3.2'
        }

        It "Should accept a value from the pipeline" {
            'https://api.example.org' | Add-FanartTVBaseURI
            Get-FanartTVBaseURI | Should -Be 'https://api.example.org/v3.2'
        }

        It "Uses the defined API version" {
            Add-FanartTVBaseURI -BaseURI 'https://api.example.org' -Version '/v3/'
            Get-FanartTVBaseURI | Should -Be 'https://api.example.org/v3'
        }

        It "Does not add the API version when the base uri already has a version" {
            Add-FanartTVBaseURI -BaseURI 'https://webservice.fanart.tv/v3.2/'
            Get-FanartTVBaseURI | Should -Be 'https://webservice.fanart.tv/v3.2'
        }

        It "Does not add an empty API version" {
            Add-FanartTVBaseURI -BaseURI 'https://api.example.org/fanart' -Version ''
            Get-FanartTVBaseURI | Should -Be 'https://api.example.org/fanart'
        }

        It "Keeps the path of a custom gateway" {
            Add-FanartTVBaseURI -BaseURI 'https://api.example.org/fanart/?a=1'
            Get-FanartTVBaseURI | Should -Be 'https://api.example.org/fanart/v3.2'
        }

        It "The default URI should NOT contain a trailing forward slash" {
            Add-FanartTVBaseURI
            Get-FanartTVBaseURI | Should -Not -Match '/$'
        }

        It "A custom URI should NOT contain a trailing forward slash" {
            Add-FanartTVBaseURI -BaseURI 'https://api.example.org/'
            Get-FanartTVBaseURI | Should -Not -Match '/$'
            Get-FanartTVBaseURI | Should -Not -Match '//v3'
        }

        It "Rejects an invalid uri <_>" -ForEach 'http://api.example.org', 'api.example.org', 'ftp://api.example.org', 'not a uri' {
            { Add-FanartTVBaseURI -BaseURI $_ } | Should -Throw '*not valid*'
            Get-FanartTVBaseURI -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

    }

    Context "[ Get-FanartTVBaseURI ] testing function" {

        It "The URI should be a string" {
            Add-FanartTVBaseURI
            Get-FanartTVBaseURI | Should -BeOfType [string]
        }

        It "If the base uri is not set a warning should be thrown" {
            Get-FanartTVBaseURI -WarningVariable UriWarning -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            $UriWarning | Should -Not -BeNullOrEmpty
        }

    }

    Context "[ Remove-FanartTVBaseURI ] testing function" {

        It "The base uri variable should no longer exist" {
            Add-FanartTVBaseURI
            Remove-FanartTVBaseURI
            Get-Variable -Name FanartTVModuleBaseURI -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "If the base uri is already gone a warning should be thrown" {
            Remove-FanartTVBaseURI -WarningVariable RemoveWarning -WarningAction SilentlyContinue
            $RemoveWarning | Should -Not -BeNullOrEmpty
        }

        It "Honors -WhatIf" {
            Add-FanartTVBaseURI -BaseURI 'https://api.example.org'
            Remove-FanartTVBaseURI -WhatIf
            Get-FanartTVBaseURI | Should -Be 'https://api.example.org/v3.2'
        }

    }

}
