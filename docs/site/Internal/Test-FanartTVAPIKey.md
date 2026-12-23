---
document type: cmdlet
external help file: Celerium.FanartTV-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.FanartTV/site/Internal/Test-FanartTVAPIKey.html
Locale: en-US
Module Name: Celerium.FanartTV
parent: GET
PlatyPS schema version: 2024-05-01
title: Test-FanartTVAPIKey
---

# Test-FanartTVAPIKey

## SYNOPSIS

Test the Fanart.tv API keys

## SYNTAX

### Test (Default)

```
Test-FanartTVAPIKey [[-BaseURI] <string>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Test-FanartTVAPIKey cmdlet tests the base URI & API keys that
are defined by the Add-FanartTVBaseURI & Add-FanartTVAPIKey cmdlets

Helpful when needing to validate general functionality or when using
RMM deployment tools

The test makes a single GET request for the images of one movie
(TMDB ID 550, Fight Club)

A 200 status code means the base URI & API keys are valid.
A 401 status code means
the API keys were not accepted

## EXAMPLES

### EXAMPLE 1

```powershell
Test-FanartTVAPIKey
```

Tests the base URI & API keys that are defined by the
Add-FanartTVBaseURI & Add-FanartTVAPIKey cmdlets

### EXAMPLE 2

```powershell
Test-FanartTVAPIKey -BaseURI https://myapi.gateway.celerium.org/v3.2
```

Tests the defined base URI & the API keys that were defined by
the Add-FanartTVAPIKey cmdlet

The full test uri in this example is:
    https://myapi.gateway.celerium.org/v3.2/movies/550

## PARAMETERS

### -BaseURI

Define the base URI for the Fanart.tv API connection
using Fanart.tv's URI or a custom URI

By default the value used is the one defined by the
Add-FanartTVBaseURI function

```yaml
Type: System.String
DefaultValue: $FanartTVModuleBaseURI
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: false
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

## OUTPUTS

## NOTES

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.FanartTV/site/Internal/Test-FanartTVAPIKey.html)
