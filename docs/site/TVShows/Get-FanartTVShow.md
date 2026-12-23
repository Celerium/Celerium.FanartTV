---
document type: cmdlet
external help file: Celerium.FanartTV-Help.xml
grand_parent: TVShows
HelpUri: https://celerium.github.io/Celerium.FanartTV/site/TVShows/Get-FanartTVShow.html
Locale: en-US
Module Name: Celerium.FanartTV
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-FanartTVShow
---

# Get-FanartTVShow

## SYNOPSIS

Retrieve all available fanart images for a specific TV Show

## SYNTAX

### Index (Default)

```
Get-FanartTVShow [-ID] <string> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-FanartTVShow cmdlet retrieves all available
fanart images for a specific TV Show

## EXAMPLES

### EXAMPLE 1

```powershell
Get-FanartTVShow -ID 76703
```

Retrieve all available fanart images for a specific TV Show

## PARAMETERS

### -ID

TV Show identifier (TVDB ID)

Examples:
    76703 - TVDB ID (Pokemon)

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

- [](https://celerium.github.io/Celerium.FanartTV/site/TVShows/Get-FanartTVShow.html)
