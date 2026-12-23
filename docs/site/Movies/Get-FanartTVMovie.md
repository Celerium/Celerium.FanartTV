---
document type: cmdlet
external help file: Celerium.FanartTV-Help.xml
grand_parent: Movies
HelpUri: https://celerium.github.io/Celerium.FanartTV/site/Movies/Get-FanartTVMovie.html
Locale: en-US
Module Name: Celerium.FanartTV
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-FanartTVMovie
---

# Get-FanartTVMovie

## SYNOPSIS

Retrieve all available fanart images for a specific movie

## SYNTAX

### Index (Default)

```
Get-FanartTVMovie [-ID] <string> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-FanartTVMovie cmdlet retrieves all available
fanart images for a specific movie

## EXAMPLES

### EXAMPLE 1

```powershell
Get-FanartTVMovie -ID 550
```

Retrieve all available fanart images for a specific movie

## PARAMETERS

### -ID

Movie identifier (TMDB ID or IMDB ID with 'tt' prefix)

Examples:
    550 - TMDB ID (Fight Club)
    tt0137523 - IMDB ID (Fight Club)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.FanartTV/site/Movies/Get-FanartTVMovie.html)
