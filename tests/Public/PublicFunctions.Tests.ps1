<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: PublicFunctions.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the public functions

.DESCRIPTION
    Pester tests that verify that every public function sends the expected request

    Every endpoint in docs/endpoints.csv must be handled by a function. No real API calls are made,
    Invoke-WebRequest is mocked & the fallback mock throws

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

BeforeDiscovery {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    $PesterTestName = (Get-Item -Path $PSCommandPath).Name

    # Pester only exposes the keys of hashtables as variables in -ForEach tests
    $Endpoints = @((Get-TestEndpointData).Public | ForEach-Object {
        @{ Category = $_.Category; EndpointUri = $_.EndpointUri; Method = $_.Method; Function = $_.Function }
    })

    $Requests = @(
        @{ Name = 'Get-FanartTVMovie';  Params = @{ ID = '550' };                                   ExpectedUri = 'https://api.example.org/v3.2/movies/550' }
        @{ Name = 'Get-FanartTVMovie';  Params = @{ ID = 'tt0137523' };                             ExpectedUri = 'https://api.example.org/v3.2/movies/tt0137523' }
        @{ Name = 'Get-FanartTVShow';   Params = @{ ID = '76703' };                                 ExpectedUri = 'https://api.example.org/v3.2/tv/76703' }
        @{ Name = 'Get-FanartTVMusic';  Params = @{ ImageType = 'Artist'; ID = 'a-b-c' };           ExpectedUri = 'https://api.example.org/v3.2/music/a-b-c' }
        @{ Name = 'Get-FanartTVMusic';  Params = @{ ImageType = 'Album'; ID = 'a-b-c' };            ExpectedUri = 'https://api.example.org/v3.2/music/albums/a-b-c' }
        @{ Name = 'Get-FanartTVMusic';  Params = @{ ImageType = 'Label'; ID = 'a-b-c' };            ExpectedUri = 'https://api.example.org/v3.2/music/labels/a-b-c' }
        @{ Name = 'Get-FanartTVLatest'; Params = @{ ResourceType = 'Movies' };                      ExpectedUri = 'https://api.example.org/v3.2/movies/latest' }
        @{ Name = 'Get-FanartTVLatest'; Params = @{ ResourceType = 'TV Shows' };                    ExpectedUri = 'https://api.example.org/v3.2/tv/latest' }
        @{ Name = 'Get-FanartTVLatest'; Params = @{ ResourceType = 'Music' };                       ExpectedUri = 'https://api.example.org/v3.2/music/latest' }
    )

}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

    Add-FanartTVBaseURI -BaseURI 'https://api.example.org'
    Add-FanartTVAPIKey -ProjectKey 'project'

    function New-FakeResponse {
        param ([string]$Content = '{"name":"test"}')
        [PSCustomObject]@{
            StatusCode          = 200
            Headers             = @{ 'Content-Type' = 'application/json' }
            RawContentStream    = [System.IO.MemoryStream]::new([System.Text.Encoding]::UTF8.GetBytes($Content))
        }
    }

    # Safety net so that a test without its own mock can never make a real request
    Mock Invoke-WebRequest -ModuleName $ModuleName { throw 'Unexpected un-mocked request' }

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the public functions with [ $PesterTestName ]" -Tag @('publicFunctions') {

    BeforeEach {
        Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse }
    }

    Context "Endpoint coverage" {

        It "[ <Method> <EndpointUri> ] is handled by [ <Function> ]" -ForEach $Endpoints {
            $Method | Should -Be 'GET'
            $Function | Should -Not -BeNullOrEmpty
            Get-Command -Name $Function -Module $ModuleName -ErrorAction SilentlyContinue | Should -Not -BeNullOrEmpty
        }

        It "Every public function is listed in the endpoints CSV" {
            $Listed = @((Get-TestEndpointData).Public.Function | Select-Object -Unique)
            foreach ($Function in 'Get-FanartTVLatest', 'Get-FanartTVMovie', 'Get-FanartTVMusic', 'Get-FanartTVShow') {
                $Listed | Should -Contain $Function
            }
        }

        It "Every internal function is listed in the endpoints CSV" {
            $Listed  = @((Get-TestEndpointData).Internal.Function)
            $Public  = @((Get-TestEndpointData).Public.Function)
            foreach ($Function in (Get-Module -Name $ModuleName).ExportedFunctions.Keys) {
                if ($Function -notin $Public) { $Listed | Should -Contain $Function }
            }
        }

    }

    Context "Requests" {

        It "[ <Name> ] sends a GET request to [ <ExpectedUri> ]" -ForEach $Requests {
            $Parameters = $Params
            & $Name @Parameters > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'GET' -and "$Uri" -eq $ExpectedUri -and $Headers['api-key'] -eq 'project'
            }
        }

        It "Returns the API response" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"name":"Fight Club","tmdb_id":"550"}' }
            (Get-FanartTVMovie -ID 550).name | Should -Be 'Fight Club'
        }

        It "Url encodes the ID" {
            Get-FanartTVMovie -ID 'a b/c' > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Uri.OriginalString -eq 'https://api.example.org/v3.2/movies/a%20b%2Fc' }
        }

        It "Accepts the ID from the pipeline" {
            '550', '551' | Get-FanartTVMovie > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 2 -Exactly
        }

        It "Rejects an empty ID" {
            { Get-FanartTVShow -ID '' } | Should -Throw
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Rejects an unknown image type" {
            { Get-FanartTVMusic -ImageType 'Movie' -ID 'a' } | Should -Throw
        }

        It "Sends the latest date as a Unix timestamp" {
            Get-FanartTVLatest -ResourceType Movies -Date ([datetime]::new(2026, 2, 21, 0, 0, 0, [System.DateTimeKind]::Utc)) > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { "$Uri" -eq 'https://api.example.org/v3.2/movies/latest?date=1771632000' }
        }

        It "Accepts the latest date as a string" {
            Get-FanartTVLatest -ResourceType Music -Date '2026-02-01' > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { "$Uri" -match '^https://api\.example\.org/v3\.2/music/latest\?date=\d{10}$' }
        }

        It "Stores the parameters of the call in the debug variable" {
            Get-FanartTVShow -ID 76703 > $null
            (Get-Variable -Name 'Get_FanartTVShow_Parameters' -Scope Global -ValueOnly)['ID'] | Should -Be '76703'
        }

    }

}
