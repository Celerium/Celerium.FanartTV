function Get-FanartTVShow {
<#
    .SYNOPSIS
        Retrieve all available fanart images for a specific TV Show

    .DESCRIPTION
        The Get-FanartTVShow cmdlet retrieves all available
        fanart images for a specific TV Show

    .PARAMETER ID
        TV Show identifier (TVDB ID)

        Examples:
            76703 - TVDB ID (Pokemon)

    .EXAMPLE
        Get-FanartTVShow -ID 76703

        Retrieve all available fanart images for a specific TV Show

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.FanartTV/site/TVShows/Get-FanartTVShow.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$ID
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/tv/$([System.Uri]::EscapeDataString($ID))"

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false

        return Invoke-FanartTVRequest -Method GET -ResourceURI $ResourceUri

    }

    end {}

}
