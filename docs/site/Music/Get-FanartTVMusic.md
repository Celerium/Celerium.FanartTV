---
document type: cmdlet
external help file: Celerium.FanartTV-Help.xml
grand_parent: Music
HelpUri: https://celerium.github.io/Celerium.FanartTV/site/Music/Get-FanartTVMusic.html
Locale: en-US
Module Name: Celerium.FanartTV
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-FanartTVMusic
---

# Get-FanartTVMusic

## SYNOPSIS

Retrieve all available music artist and album images

## SYNTAX

### Index (Default)

```
Get-FanartTVMusic [-ImageType] <string> [-ID] <string> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-FanartTVMusic cmdlet retrieves all available
music artist and album images

## EXAMPLES

### EXAMPLE 1

```powershell
Get-FanartTVMusic -ImageType Artist -ID 20244d07-534f-4eff-b4d4-930878889970
```

Retrieve all available fanart artist images for a specific music artist

### EXAMPLE 2

```powershell
Get-FanartTVMusic -ImageType Album -ID 70816f08-b7d1-4e77-817e-8c1426751de0
```

Retrieve all available fanart album images for a specific music album

### EXAMPLE 3

```powershell
Get-FanartTVMusic -ImageType Label -ID be994c3e-0527-404f-b8f9-455e217e83d2
```

Retrieve all available fanart label images for a specific music label

## PARAMETERS

### -ID

MusicBrainz Artist ID (MBID)
MusicBrainz Release Group ID
MusicBrainz Label ID

Examples:
    Artist  - 20244d07-534f-4eff-b4d4-930878889970 - MusicBrainz ID (Taylor Swift)
    Album   - 70816f08-b7d1-4e77-817e-8c1426751de0 - MusicBrainz Release Group ID (Taylor Swift)
    Label   - be994c3e-0527-404f-b8f9-455e217e83d2 - MusicBrainz Label ID (Profile Records)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 1
  IsRequired: true
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ImageType

What type of image to retrieve

Allowed values:
    'Artist','Album','Label'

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

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.FanartTV/site/Music/Get-FanartTVMusic.html)
