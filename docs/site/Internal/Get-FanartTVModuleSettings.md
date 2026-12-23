---
document type: cmdlet
external help file: Celerium.FanartTV-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.FanartTV/site/Internal/Get-FanartTVModuleSettings.html
Locale: en-US
Module Name: Celerium.FanartTV
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-FanartTVModuleSettings
---

# Get-FanartTVModuleSettings

## SYNOPSIS

Gets the saved FanartTV configuration settings

## SYNTAX

### Index (Default)

```
Get-FanartTVModuleSettings [[-FanartTVConfigPath] <string>] [[-FanartTVConfigFile] <string>]
 [-OpenConfigFile] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-FanartTVModuleSettings cmdlet gets the saved FanartTV configuration settings
from the local system

By default the configuration file is stored in the following location:
    $env:USERPROFILE\Celerium.FanartTV

## EXAMPLES

### EXAMPLE 1

```powershell
Get-FanartTVModuleSettings
```

Gets the contents of the configuration file that was created with the
Export-FanartTVModuleSettings

The default location of the FanartTV configuration file is:
    $env:USERPROFILE\Celerium.FanartTV\config.psd1

### EXAMPLE 2

```powershell
Get-FanartTVModuleSettings -FanartTVConfigPath C:\Celerium.FanartTV -FanartTVConfigFile MyConfig.psd1 -OpenConfigFile
```

Opens the configuration file from the defined location in the default editor

The location of the FanartTV configuration file in this example is:
    C:\Celerium.FanartTV\MyConfig.psd1

## PARAMETERS

### -FanartTVConfigFile

Define the name of the FanartTV configuration file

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

Define the location to store the FanartTV configuration file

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

### -OpenConfigFile

Opens the FanartTV configuration file

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases:
- OpenConfFile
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

- [](https://celerium.github.io/Celerium.FanartTV/site/Internal/Get-FanartTVModuleSettings.html)
