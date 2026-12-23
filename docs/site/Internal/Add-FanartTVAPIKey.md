---
document type: cmdlet
external help file: Celerium.FanartTV-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.FanartTV/site/Internal/Add-FanartTVAPIKey.html
Locale: en-US
Module Name: Celerium.FanartTV
parent: PUT
PlatyPS schema version: 2024-05-01
title: Add-FanartTVAPIKey
---

# Add-FanartTVAPIKey

## SYNOPSIS

Sets the API keys used to authenticate all API calls

## SYNTAX

### AsPlainText (Default)

```
Add-FanartTVAPIKey [[-PersonalKey] <string>] [[-ProjectKey] <string>] [<CommonParameters>]
```

### AsSecureString

```
Add-FanartTVAPIKey [-PersonalKeySecureString <securestring>]
 [-ProjectKeySecureString <securestring>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Set-FanartTVAPIKey

## DESCRIPTION

The Add-FanartTVAPIKey cmdlet sets the personal and\or project API keys which
are used to authenticate all API calls made to the Fanart.tv API

The keys are stored in memory as a SecureString.
At least one key is required,
a key that is not defined is removed so the keys of an earlier call are never mixed

Fanart.tv API keys are created at https://fanart.tv/get-an-api-key/

    Project key     - Sent as the api-key, identifies the project or application
    Personal key    - Sent as the client-key, identifies the user

When both keys are provided, the personal key determines the access tier
(2-day delay instead of 7-day)

## EXAMPLES

### EXAMPLE 1

```powershell
Add-FanartTVAPIKey
```

Prompts to enter in the personal API key which will be
stored as a SecureString

### EXAMPLE 2

```powershell
Add-FanartTVAPIKey -ProjectKey 8765309
```

Adds the project key which will be stored as a SecureString

### EXAMPLE 3

```powershell
Add-FanartTVAPIKey -PersonalKey 123456 -ProjectKey 8765309
```

Adds both project & personal keys which will be
stored as a SecureString

### EXAMPLE 4

```powershell
Add-FanartTVAPIKey -ProjectKeySecureString (Read-Host -AsSecureString)
```

Stores an existing SecureString object as the project key

## PARAMETERS

### -PersonalKey

Defines your personal API key (client key) as plain text

If no key is defined the cmdlet will prompt you to enter the personal key
which will be stored as a SecureString

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- ClientKey
ParameterSets:
- Name: AsPlainText
  Position: 0
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -PersonalKeySecureString

Input a SecureString object containing the personal API key

```yaml
Type: System.Security.SecureString
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: AsSecureString
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ProjectKey

Defines your project API key (api key) as plain text

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- ApiKey
ParameterSets:
- Name: AsPlainText
  Position: 1
  IsRequired: false
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ProjectKeySecureString

Input a SecureString object containing the project API key

```yaml
Type: System.Security.SecureString
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: AsSecureString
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

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.FanartTV/site/Internal/Add-FanartTVAPIKey.html)
