function Get-FanartTVLatest {
<#
    .SYNOPSIS
        Retrieve the latest fanart images for a specific resource type

    .DESCRIPTION
        The Get-FanartTVLatest cmdlet retrieves the latest fanart
        images for a specific resource type

        Resource types are Movies, TV Shows, & Music

    .PARAMETER ResourceType
        What type of latest resource to retrieve

        Allowed values:
            'Movies','TV Shows','Music'

    .PARAMETER Date
        Date to return items updated after

        By default, the API returns items updated in the last 2 days

        The date is converted to a Unix timestamp (seconds)

        Example:
            2026-02-21 = 1771632000 (UTC)

    .EXAMPLE
        Get-FanartTVLatest -ResourceType Movies

        Retrieve all available fanart images for movies updated in the
        past 2 days

    .EXAMPLE
        Get-FanartTVLatest -ResourceType Movies -Date '2026-02-01'

        Retrieve all available fanart images for movies updated since
        the defined date

    .EXAMPLE
        Get-FanartTVLatest -ResourceType 'TV Shows' -Date (Get-Date).AddHours(-12)

        Retrieve all available fanart images for TV shows updated in the
        past 12 hours

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.FanartTV/site/Latest/Get-FanartTVLatest.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter(Mandatory = $true)]
        [ValidateSet('Movies','TV Shows','Music')]
        [string]$ResourceType,

        [Parameter(Mandatory = $false, ValueFromPipeline = $true)]
        [ValidateNotNull()]
        [datetime]$Date
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($ResourceType){
            'Movies'    { $ResourceUri = "/movies/latest" }
            'TV Shows'  { $ResourceUri = "/tv/latest" }
            'Music'     { $ResourceUri = "/music/latest" }
        }

        $UriParameters = @{}
        if ($PSBoundParameters.ContainsKey('Date')) { $UriParameters['date'] = ([DateTimeOffset]$Date).ToUnixTimeSeconds() }

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false

        return Invoke-FanartTVRequest -Method GET -ResourceURI $ResourceUri -UriFilter $UriParameters

    }

    end {}

}
