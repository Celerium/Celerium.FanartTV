---
document type: cmdlet
external help file: Celerium.FanartTV-Help.xml
grand_parent: Latest
HelpUri: https://celerium.github.io/Celerium.FanartTV/site/Latest/Get-FanartTVLatest.html
Locale: en-US
Module Name: Celerium.FanartTV
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-FanartTVLatest
---

# Get-FanartTVLatest

## SYNOPSIS

Retrieve the latest fanart images for a specific resource type

## SYNTAX

### Index (Default)

```
Get-FanartTVLatest [-ResourceType] <string> [[-Date] <datetime>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-FanartTVLatest cmdlet retrieves the latest fanart
images for a specific resource type

Resource types are Movies, TV Shows, & Music

## EXAMPLES

### EXAMPLE 1

```powershell
Get-FanartTVLatest -ResourceType Movies
```

Retrieve all available fanart images for movies updated in the
past 2 days

### EXAMPLE 2

```powershell
Get-FanartTVLatest -ResourceType Movies -Date '2026-02-01'
```

Retrieve all available fanart images for movies updated since
the defined date

### EXAMPLE 3

```powershell
Get-FanartTVLatest -ResourceType 'TV Shows' -Date (Get-Date).AddHours(-12)
```

Retrieve all available fanart images for TV shows updated in the
past 12 hours

## PARAMETERS

### -Date

Date to return items updated after

By default, the API returns items updated in the last 2 days

The date is converted to a Unix timestamp (seconds)

Example:
    2026-02-21 = 1771632000 (UTC)

```yaml
Type: System.DateTime
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 1
  IsRequired: false
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ResourceType

What type of latest resource to retrieve

Allowed values:
    'Movies','TV Shows','Music'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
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

### System.DateTime

{{ Fill in the Description }}

## OUTPUTS

## NOTES

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.FanartTV/site/Latest/Get-FanartTVLatest.html)
