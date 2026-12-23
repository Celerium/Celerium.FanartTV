---
document type: cmdlet
external help file: Celerium.FanartTV-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.FanartTV/site/Internal/Get-FanartTVAPIKey.html
Locale: en-US
Module Name: Celerium.FanartTV
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-FanartTVAPIKey
---

# Get-FanartTVAPIKey

## SYNOPSIS

Gets the Fanart.tv API keys

## SYNTAX

### Index (Default)

```
Get-FanartTVAPIKey [-AsPlainText] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-FanartTVAPIKey cmdlet gets the Fanart.tv personal & project API keys
from the global variables and returns them as an object

By default the keys are returned as a SecureString, a key that is not set is $null

## EXAMPLES

### EXAMPLE 1

```powershell
Get-FanartTVAPIKey
```

Gets the API keys and returns them as an object with the
keys as a SecureString

### EXAMPLE 2

```powershell
Get-FanartTVAPIKey -AsPlainText
```

Gets and decrypts the API keys from the global variables and
returns them as an object with the keys as plain text

## PARAMETERS

### -AsPlainText

Decrypt and return the API keys in plain text

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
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

- [](https://celerium.github.io/Celerium.FanartTV/site/Internal/Get-FanartTVAPIKey.html)
