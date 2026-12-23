---
document type: cmdlet
external help file: Celerium.FanartTV-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.FanartTV/site/Internal/Add-FanartTVBaseURI.html
Locale: en-US
Module Name: Celerium.FanartTV
parent: PUT
PlatyPS schema version: 2024-05-01
title: Add-FanartTVBaseURI
---

# Add-FanartTVBaseURI

## SYNOPSIS

Sets the base URI for the Fanart.tv API connection

## SYNTAX

### Set (Default)

```
Add-FanartTVBaseURI [[-BaseURI] <string>] [[-Version] <string>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Set-FanartTVBaseURI

## DESCRIPTION

The Add-FanartTVBaseURI cmdlet sets the base URI which is used
to construct the full URI for all API calls

The API version is appended to the base URI.
When the base URI already ends
with an API version such as /v3.2, the version is not appended again

## EXAMPLES

### EXAMPLE 1

```powershell
Add-FanartTVBaseURI
```

The base URI will use https://webservice.fanart.tv/v3.2

### EXAMPLE 2

```powershell
Add-FanartTVBaseURI -BaseURI 'https://gateway.celerium.org'
```

The base URI will use https://gateway.celerium.org/v3.2

### EXAMPLE 3

```powershell
'https://webservice.fanart.tv/v3.2' | Add-FanartTVBaseURI
```

The base URI is passed in from the pipeline and will use https://webservice.fanart.tv/v3.2

## PARAMETERS

### -BaseURI

Sets the base URI for the Fanart.tv API connection.
Helpful
if using a custom API gateway

The URL must use https

The default value is 'https://webservice.fanart.tv'

```yaml
Type: System.String
DefaultValue: https://webservice.fanart.tv
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: false
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Version

Sets the API version to use

Note: Module was built and tested on v3.2 only

The default value is 'v3.2'

```yaml
Type: System.String
DefaultValue: v3.2
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 1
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

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.FanartTV/site/Internal/Add-FanartTVBaseURI.html)
