<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Invoke-FanartTVRequest.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Invoke-FanartTVRequest function

.DESCRIPTION
    Pester tests for the Invoke-FanartTVRequest function

    No real API calls are made, Invoke-WebRequest is mocked in every test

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

    Add-FanartTVBaseURI -BaseURI 'https://api.example.org'
    Add-FanartTVAPIKey -PersonalKey 'personal' -ProjectKey 'project'

    function New-FakeResponse {
        param ([string]$Content, [string]$ContentType = 'application/json; charset=utf-8')
        [PSCustomObject]@{
            StatusCode          = 200
            Headers             = @{ 'Content-Type' = $ContentType }
            RawContentStream    = [System.IO.MemoryStream]::new([System.Text.Encoding]::UTF8.GetBytes($Content))
        }
    }

    Mock Start-Sleep -ModuleName $ModuleName {}

    # Safety net so that a test without its own mock can never make a real request
    Mock Invoke-WebRequest -ModuleName $ModuleName { throw 'Unexpected un-mocked request' }
}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $CommandName = $PesterTestName -replace '.Tests.ps1',''
}

Describe "Testing [ $CommandName ] function with [ $PesterTestName ]" -Tag @('apiCalls') {

    Context "[ $CommandName ] request building" {

        BeforeEach {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"name":"Fight Club","tmdb_id":"550"}' }
        }

        AfterEach {
            Add-FanartTVBaseURI -BaseURI 'https://api.example.org'
            Add-FanartTVAPIKey -PersonalKey 'personal' -ProjectKey 'project'
        }

        It "Only supports the GET method" {
            $Attribute = (Get-Command Invoke-FanartTVRequest).Parameters['Method'].Attributes | Where-Object { $_ -is [System.Management.Automation.ValidateSetAttribute] }
            $Attribute.ValidValues | Should -Be @('GET')
        }

        It "Throws when the API keys are not set" {
            Remove-FanartTVAPIKey
            { Invoke-FanartTVRequest -ResourceURI '/movies/550' } | Should -Throw '*Add-FanartTVAPIKey*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Throws when the base uri is not set" {
            Remove-FanartTVBaseURI
            { Invoke-FanartTVRequest -ResourceURI '/movies/550' } | Should -Throw '*Add-FanartTVBaseURI*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Sends a GET request with both keys as headers, the user agent, & the query string" {
            Invoke-FanartTVRequest -ResourceURI '/movies/latest' -UriFilter @{ date = 1771632000 } > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'GET' -and "$Uri" -eq 'https://api.example.org/v3.2/movies/latest?date=1771632000' -and
                $Headers['api-key'] -eq 'project' -and $Headers['client-key'] -eq 'personal' -and
                $Headers['Accept'] -eq 'application/json' -and $UserAgent -match '^Celerium.FanartTV/'
            }
        }

        It "Never sends the API keys in the url" {
            Invoke-FanartTVRequest -ResourceURI '/movies/550' > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { "$Uri" -notmatch 'project|personal|api_key|client_key' }
        }

        It "Sends only the project key as the api-key header" {
            Add-FanartTVAPIKey -ProjectKey 'project'
            Invoke-FanartTVRequest -ResourceURI '/movies/550' > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Headers['api-key'] -eq 'project' -and -not $Headers.ContainsKey('client-key')
            }
        }

        It "Sends only the personal key as the client-key header" {
            Add-FanartTVAPIKey -PersonalKey 'personal'
            Invoke-FanartTVRequest -ResourceURI '/movies/550' > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Headers['client-key'] -eq 'personal' -and -not $Headers.ContainsKey('api-key')
            }
        }

        It "Adds a missing leading slash to the resource uri" {
            Invoke-FanartTVRequest -ResourceURI 'movies/550' > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { "$Uri" -eq 'https://api.example.org/v3.2/movies/550' }
        }

        It "Sends additional headers but never overwrites the API key headers" {
            Invoke-FanartTVRequest -ResourceURI '/movies/550' -Headers @{ 'X-Test' = '1'; 'api-key' = 'other'; 'client-key' = 'other' } > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Headers['X-Test'] -eq '1' -and $Headers['api-key'] -eq 'project' -and $Headers['client-key'] -eq 'personal'
            }
        }

        It "Does not store the API keys in the debug variable" {
            Invoke-FanartTVRequest -ResourceURI '/movies/550' > $null
            $DebugValue = Get-Variable -Name 'Invoke_FanartTVRequest_Parameters' -Scope Global -ValueOnly
            $DebugValue.Headers['api-key'] | Should -Be '*******'
            $DebugValue.Headers['client-key'] | Should -Be '*******'
            ($DebugValue.Headers.Values -join ' ') | Should -Not -Match 'project|personal'
        }

    }

    Context "[ $CommandName ] response handling" {

        It "Returns an object response as is" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"name":"Fight Club","tmdb_id":"550"}' }
            $Result = Invoke-FanartTVRequest -ResourceURI '/movies/550'
            $Result.name | Should -Be 'Fight Club'
            $Result.tmdb_id | Should -Be '550'
        }

        It "Returns the items of an array response" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '[{"tmdb_id":"1"},{"tmdb_id":"2"}]' }
            @(Invoke-FanartTVRequest -ResourceURI '/movies/latest').tmdb_id | Should -Be @('1', '2')
        }

        It "Returns an array response with one item" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '[{"tmdb_id":"1"}]' }
            $Result = @(Invoke-FanartTVRequest -ResourceURI '/movies/latest')
            $Result.Count | Should -Be 1
            $Result[0].tmdb_id | Should -Be '1'
        }

        It "Returns nothing for an empty array response" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '[]' }
            Invoke-FanartTVRequest -ResourceURI '/movies/latest' | Should -BeNullOrEmpty
        }

        It "Returns an empty object for an empty response" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '' }
            Invoke-FanartTVRequest -ResourceURI '/movies/550' | Should -BeOfType [System.Management.Automation.PSCustomObject]
        }

        It "Returns text responses as a string" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content 'OK' -ContentType 'text/plain' }
            Invoke-FanartTVRequest -ResourceURI '/example' | Should -Be 'OK'
        }

        It "Decodes non ASCII characters as UTF-8" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content ('{"name":"Am' + [char]0x00E9 + 'lie"}') -ContentType 'application/json' }
            (Invoke-FanartTVRequest -ResourceURI '/movies/194').name | Should -Be ('Am' + [char]0x00E9 + 'lie')
        }

    }

    Context "[ $CommandName ] error handling" {

        It "Does not retry a [ <Status> ] response" -ForEach @(
            @{ Status = 400; Message = '*400*' }
            @{ Status = 401; Message = '*401*Unauthorized*' }
            @{ Status = 403; Message = '*403*Forbidden*' }
            @{ Status = 404; Message = '*404*' }
        ) {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('failed')
                $Ex.Response = [PSCustomObject]@{ StatusCode = $Status; Headers = @{} }
                throw $Ex
            }
            { Invoke-FanartTVRequest -ResourceURI '/movies/550' -WarningAction SilentlyContinue } | Should -Throw $Message
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Retries a [ <_> ] response & then succeeds" -ForEach 429, 502, 503, 504 {
            $Script:Attempt = 0
            $Status = $_
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Script:Attempt++
                if ($Script:Attempt -lt 2) {
                    $Ex = [FakeHttpException]::new('unavailable')
                    $Ex.Response = [PSCustomObject]@{ StatusCode = $Status; Headers = @{} }
                    throw $Ex
                }
                New-FakeResponse -Content '{"tmdb_id":"550"}'
            }

            (Invoke-FanartTVRequest -ResourceURI '/movies/550' -WarningAction SilentlyContinue).tmdb_id | Should -Be '550'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 2 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Stops after the maximum number of retries" {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('unavailable')
                $Ex.Response = [PSCustomObject]@{ StatusCode = 503; Headers = @{} }
                throw $Ex
            }
            { Invoke-FanartTVRequest -ResourceURI '/movies/550' -WarningAction SilentlyContinue } | Should -Throw '*Maximum retry attempts*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 3 -Exactly
        }

        It "Honors the Retry-After header when rate limited" {
            $Script:Attempt = 0
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Script:Attempt++
                if ($Script:Attempt -lt 2) {
                    $Ex = [FakeHttpException]::new('rate limited')
                    $Ex.Response = [PSCustomObject]@{ StatusCode = 429; Headers = @{ 'Retry-After' = '7' } }
                    throw $Ex
                }
                New-FakeResponse -Content '{"tmdb_id":"550"}'
            }

            Invoke-FanartTVRequest -ResourceURI '/movies/550' -WarningAction SilentlyContinue > $null
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Seconds -eq 7 }
        }

        It "Uses the API error detail in the exception message" {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('Not Found')
                $Ex.Response = [PSCustomObject]@{ StatusCode = 404; Headers = @{} }
                $Record = [System.Management.Automation.ErrorRecord]::new($Ex, 'NotFound', 'ObjectNotFound', $null)
                $Record.ErrorDetails = [System.Management.Automation.ErrorDetails]::new('{"error":"Movie not found"}')
                throw $Record
            }
            { Invoke-FanartTVRequest -ResourceURI '/movies/999999' -WarningAction SilentlyContinue } | Should -Throw '*Movie not found*'
        }

    }

}
