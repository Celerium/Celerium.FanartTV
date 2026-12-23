---
document type: cmdlet
external help file: Celerium.FanartTV-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.FanartTV/site/Internal/Export-FanartTVModuleSettings.html
Locale: en-US
Module Name: Celerium.FanartTV
parent: PUT
PlatyPS schema version: 2024-05-01
title: Export-FanartTVModuleSettings
---

# Export-FanartTVModuleSettings

## SYNOPSIS

Exports the Fanart.tv BaseURI, API, & JSON configuration information to file

## SYNTAX

### Set (Default)

```
Export-FanartTVModuleSettings [[-FanartTVConfigPath] <string>] [[-FanartTVConfigFile] <string>]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Export-FanartTVModuleSettings cmdlet exports the Fanart.tv BaseURI, API, & JSON configuration information to file

Making use of PowerShell's System.Security.SecureString type, exporting module settings encrypts your API keys in a format
that can only be unencrypted with the your Windows account as this encryption is tied to your user principal
This means that you cannot copy your configuration file to another computer or user account and expect it to work

On Linux & macOS the SecureString is NOT encrypted, it is recommended to use the FANARTTV_BASE_URI,
FANARTTV_PROJECT_KEY, & FANARTTV_PERSONAL_KEY environment variables or a secret store instead

## EXAMPLES

### EXAMPLE 1

```powershell
Export-FanartTVModuleSettings
```

Validates that the BaseURI, API keys, and JSON depth are set then exports their values
to the current user's Fanart.tv configuration file located at:
    $env:USERPROFILE\Celerium.FanartTV\config.psd1

### EXAMPLE 2

```powershell
Export-FanartTVModuleSettings -FanartTVConfigPath C:\Celerium.FanartTV -FanartTVConfigFile MyConfig.psd1
```

Validates that the BaseURI, API keys, and JSON depth are set then exports their values
to the current user's Fanart.tv configuration file located at:
    C:\Celerium.FanartTV\MyConfig.psd1

## PARAMETERS

### -FanartTVConfigFile

Define the name of the Fanart.tv configuration file

By default the configuration file is named:
    config.psd1

```yaml
Type: System.String
DefaultValue: config.psd1
SupportsWildcards: false
Aliases:
- FanartTVConfFile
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

### -FanartTVConfigPath

Define the location to store the Fanart.tv configuration file

By default the configuration file is stored in the following location:
    $env:USERPROFILE\Celerium.FanartTV

```yaml
Type: System.String
DefaultValue: $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.FanartTV"}else{".Celerium.FanartTV"}) )
SupportsWildcards: false
Aliases:
- FanartTVConfPath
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

- [](https://celerium.github.io/Celerium.FanartTV/site/Internal/Export-FanartTVModuleSettings.html)
