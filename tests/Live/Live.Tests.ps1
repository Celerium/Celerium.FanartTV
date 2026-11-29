<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Live.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Optional read-only integration tests against the real Fanart.tv API

.DESCRIPTION
    Pester tests that make real GET requests against the Fanart.tv API

    These tests are tagged with 'Live' and are excluded by default. They are skipped unless
    at least one of the following API key environment variables is set:

        FANARTTV_PROJECT_KEY    A Fanart.tv project API key (api-key)
        FANARTTV_PERSONAL_KEY   A Fanart.tv personal API key (client-key)
        FANARTTV_BASE_URI       Optional, by default https://webservice.fanart.tv/v3.2 is used

    The Fanart.tv API is read-only, every request is a GET request. Only a small number of
    requests is made to respect the rate limits

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    .\build\Invoke-PesterTests.ps1 -Version 2.0.0 -IncludeTag Live -ExcludeTag Online

    Runs only the live tests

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

BeforeDiscovery {
    $PesterTestName     = (Get-Item -Path $PSCommandPath).Name
    $LiveConfigured     = [bool]($env:FANARTTV_PROJECT_KEY -or $env:FANARTTV_PERSONAL_KEY)
}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    if ($env:FANARTTV_PROJECT_KEY -or $env:FANARTTV_PERSONAL_KEY) {
        Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget -KeepEnvironment
    }

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the live read-only functions of [ $ModuleName ] with [ $PesterTestName ]" -Tag @('Live') -Skip:(-not $LiveConfigured) {

    Context "Authentication" {

        It "Test-FanartTVAPIKey returns a 200 status code" {
            (Test-FanartTVAPIKey).StatusCode | Should -Be 200
        }

    }

    Context "Images" {

        It "Get-FanartTVMovie returns the images of a movie by TMDB ID" {
            $Movie = Get-FanartTVMovie -ID 550
            $Movie.tmdb_id | Should -Be '550'
            $Movie.name | Should -Not -BeNullOrEmpty
        }

        It "Get-FanartTVShow returns the images of a TV show" {
            (Get-FanartTVShow -ID 76703).thetvdb_id | Should -Be '76703'
        }

        It "Get-FanartTVMusic returns the images of an artist" {
            (Get-FanartTVMusic -ImageType Artist -ID '20244d07-534f-4eff-b4d4-930878889970').mbid_id | Should -Be '20244d07-534f-4eff-b4d4-930878889970'
        }

        It "Get-FanartTVLatest returns the latest movies" {
            { Get-FanartTVLatest -ResourceType Movies -Date (Get-Date).AddHours(-6) } | Should -Not -Throw
        }

        It "A movie that does not exist throws a 404 error" {
            { Get-FanartTVMovie -ID 999999999999 -WarningAction SilentlyContinue } | Should -Throw '*404*'
        }

    }

}
