---
document type: cmdlet
external help file: Celerium.FanartTV-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.FanartTV/site/Internal/Import-FanartTVModuleSettings.html
Locale: en-US
Module Name: Celerium.FanartTV
parent: GET
PlatyPS schema version: 2024-05-01
title: Import-FanartTVModuleSettings
---

# Import-FanartTVModuleSettings

## SYNOPSIS

Imports the Fanart.tv BaseURI, API, & JSON configuration information to the current session

## SYNTAX

### Set (Default)

```
Import-FanartTVModuleSettings [[-FanartTVConfigPath] <string>] [[-FanartTVConfigFile] <string>]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Import-FanartTVModuleSettings cmdlet imports the Fanart.tv BaseURI, API, & JSON configuration
information stored in the Fanart.tv configuration file to the users current session

By default the configuration file is stored in the following location:
    $env:USERPROFILE\Celerium.FanartTV

When no configuration file exists the default base URI (https://webservice.fanart.tv/v3.2) is used

The FANARTTV_BASE_URI, FANARTTV_PROJECT_KEY, & FANARTTV_PERSONAL_KEY environment variables
are also supported and take precedence over the values stored in the configuration file

## EXAMPLES

### EXAMPLE 1

```powershell
Import-FanartTVModuleSettings
```

Validates that the configuration file created with the Export-FanartTVModuleSettings cmdlet exists
then imports the stored data into the current users session

The default location of the Fanart.tv configuration file is:
    $env:USERPROFILE\Celerium.FanartTV\config.psd1

### EXAMPLE 2

```powershell
Import-FanartTVModuleSettings -FanartTVConfigPath C:\Celerium.FanartTV -FanartTVConfigFile MyConfig.psd1
```

Validates that the configuration file created with the Export-FanartTVModuleSettings cmdlet exists
then imports the stored data into the current users session

The location of the Fanart.tv configuration file in this example is:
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

- [](https://celerium.github.io/Celerium.FanartTV/site/Internal/Import-FanartTVModuleSettings.html)
