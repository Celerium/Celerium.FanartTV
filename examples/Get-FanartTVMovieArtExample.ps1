<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Get-FanartTVMovieArtExample.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-21
        EMAIL:   celerium@celerium.org

.SYNOPSIS
    Returns the best rated image of each image type of one or more movies

.DESCRIPTION
    The Get-FanartTVMovieArtExample script returns the best rated (most liked) image
    of each image type (posters, logos, backgrounds, etc.) of one or more movies

    Only read-only (GET) requests are made

.PARAMETER ID
    One or more movie identifiers (TMDB ID or IMDB ID with 'tt' prefix)

.PARAMETER ProjectKey
    The Fanart.tv project API key as a SecureString

    When not defined the API keys that were loaded when the module was imported are used
    (Export-FanartTVModuleSettings or the FANARTTV_* environment variables)

.PARAMETER Language
    Only use images of this language, images without a language are always used

    Default value: en

.EXAMPLE
    .\Get-FanartTVMovieArtExample.ps1 -ID 550

    Returns the best rated image of each image type of the movie Fight Club

.EXAMPLE
    .\Get-FanartTVMovieArtExample.ps1 -ID 550, tt0133093 -ProjectKey (Read-Host -AsSecureString) | Export-Csv -Path .\MovieArt.csv -NoTypeInformation

    Saves the best rated images of two movies to a CSV file

.LINK
    https://celerium.github.io/Celerium.FanartTV/

#>

#Requires -Version 5.1
#Requires -Modules @{ ModuleName = 'Celerium.FanartTV'; ModuleVersion = '2.0.0' }

[CmdletBinding()]
param (
    [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
    [ValidateNotNullOrEmpty()]
    [string[]]$ID,

    [Parameter(Mandatory = $false)]
    [securestring]$ProjectKey,

    [Parameter(Mandatory = $false)]
    [string]$Language = 'en'
)

begin {

    if ($ProjectKey) { Add-FanartTVAPIKey -ProjectKeySecureString $ProjectKey }

    # Properties of a movie response that are not image lists
    $InfoProperties = 'name', 'tmdb_id', 'imdb_id', 'image_count'

}

process {

    foreach ($MovieId in $ID) {

        Write-Verbose "Getting the images of movie [ $MovieId ]"

        try { $Movie = Get-FanartTVMovie -ID $MovieId -WarningAction SilentlyContinue }
        catch {
            Write-Warning "Unable to get the images of movie [ $MovieId ] - $($_.Exception.Message)"
            continue
        }

        $ImageTypes = $Movie.PSObject.Properties | Where-Object { $_.Name -notin $InfoProperties -and $_.Name -notlike '*_count' -and $_.Value -is [array] }

        foreach ($ImageType in $ImageTypes) {

            $Best = $ImageType.Value |
                        Where-Object { -not $_.lang -or $_.lang -eq $Language -or $_.lang -eq '00' } |
                            Sort-Object -Property @{ Expression = { [int]$_.likes } } -Descending |
                                Select-Object -First 1

            if ($Best) {
                [PSCustomObject]@{
                    Movie       = $Movie.name
                    TmdbId      = $Movie.tmdb_id
                    ImageType   = $ImageType.Name
                    Language    = $Best.lang
                    Likes       = [int]$Best.likes
                    Url         = $Best.url
                }
            }

        }

    }

}

end {}
