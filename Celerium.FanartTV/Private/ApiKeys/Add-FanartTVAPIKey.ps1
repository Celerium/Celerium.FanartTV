function Add-FanartTVAPIKey {
<#
    .SYNOPSIS
        Sets the API keys used to authenticate all API calls

    .DESCRIPTION
        The Add-FanartTVAPIKey cmdlet sets the personal and\or project API keys which
        are used to authenticate all API calls made to the Fanart.tv API

        The keys are stored in memory as a SecureString. At least one key is required,
        a key that is not defined is removed so the keys of an earlier call are never mixed

        Fanart.tv API keys are created at https://fanart.tv/get-an-api-key/

            Project key     - Sent as the api-key, identifies the project or application
            Personal key    - Sent as the client-key, identifies the user

        When both keys are provided, the personal key determines the access tier
        (2-day delay instead of 7-day)

    .PARAMETER PersonalKey
        Defines your personal API key (client key) as plain text

        If no key is defined the cmdlet will prompt you to enter the personal key
        which will be stored as a SecureString

    .PARAMETER ProjectKey
        Defines your project API key (api key) as plain text

    .PARAMETER PersonalKeySecureString
        Input a SecureString object containing the personal API key

    .PARAMETER ProjectKeySecureString
        Input a SecureString object containing the project API key

    .EXAMPLE
        Add-FanartTVAPIKey

        Prompts to enter in the personal API key which will be
        stored as a SecureString

    .EXAMPLE
        Add-FanartTVAPIKey -ProjectKey 8765309

        Adds the project key which will be stored as a SecureString

    .EXAMPLE
        Add-FanartTVAPIKey -PersonalKey 123456 -ProjectKey 8765309

        Adds both project & personal keys which will be
        stored as a SecureString

    .EXAMPLE
        Add-FanartTVAPIKey -ProjectKeySecureString (Read-Host -AsSecureString)

        Stores an existing SecureString object as the project key

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.FanartTV/site/Internal/Add-FanartTVAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'AsPlainText')]
    [Alias('Set-FanartTVAPIKey')]
    Param (
        [Parameter(Mandatory = $false, Position = 0, ParameterSetName = 'AsPlainText')]
        [Alias('ClientKey')]
        [AllowEmptyString()]
        [string]$PersonalKey,

        [Parameter(Mandatory = $false, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'AsPlainText')]
        [Alias('ApiKey')]
        [AllowEmptyString()]
        [string]$ProjectKey,

        [Parameter(Mandatory = $false, ParameterSetName = 'AsSecureString')]
        [securestring]$PersonalKeySecureString,

        [Parameter(Mandatory = $false, ParameterSetName = 'AsSecureString')]
        [securestring]$ProjectKeySecureString
    )

    begin {}

    process {

        switch ($PSCmdlet.ParameterSetName) {

            'AsPlainText'       {
                $PersonalSecureString   = if ($PersonalKey) { ConvertTo-SecureString $PersonalKey -AsPlainText -Force } else { $null }
                $ProjectSecureString    = if ($ProjectKey)  { ConvertTo-SecureString $ProjectKey -AsPlainText -Force }  else { $null }

                if (-not $PersonalSecureString -and -not $ProjectSecureString) {
                    $PersonalSecureString = Read-Host -Prompt 'Please enter your personal API key' -AsSecureString
                }
            }

            'AsSecureString'    {
                $PersonalSecureString   = $PersonalKeySecureString
                $ProjectSecureString    = $ProjectKeySecureString
            }

        }

        if ( (-not $PersonalSecureString -or $PersonalSecureString.Length -eq 0) -and (-not $ProjectSecureString -or $ProjectSecureString.Length -eq 0) ) {
            throw 'No API key was provided, define a personal and\or project key'
        }

        foreach ($Name in 'FanartTVModulePersonalApiKey', 'FanartTVModuleProjectApiKey') {
            Remove-Variable -Name $Name -Scope Global -Force -ErrorAction SilentlyContinue
        }

        if ($PersonalSecureString -and $PersonalSecureString.Length -gt 0) {
            Set-Variable -Name 'FanartTVModulePersonalApiKey' -Value $PersonalSecureString -Option ReadOnly -Scope Global -Force
        }

        if ($ProjectSecureString -and $ProjectSecureString.Length -gt 0) {
            Set-Variable -Name 'FanartTVModuleProjectApiKey' -Value $ProjectSecureString -Option ReadOnly -Scope Global -Force
        }

    }

    end {}

}
