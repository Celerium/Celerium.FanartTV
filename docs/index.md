---
Module Name: Celerium.FanartTV
online version: https://github.com/Celerium/Celerium.FanartTV
title: Home
has_children: true
layout: default
nav_order: 1
---

<h1 align="center">
  <br>
  <a href="https://celerium.org"><img src="https://raw.githubusercontent.com/Celerium/Celerium.FanartTV/refs/heads/main/.github/images/PoSHGallery_Celerium.FanartTV.png" alt="Celerium.FanartTV" width="200"></a>
  <br>
  Celerium.FanartTV
  <br>
</h1>

[![CI][CI-shield]][CI-url]
[![GitHub_Pages][GitHub_Pages-shield]][GitHub_Pages-url]

[![PoshGallery_Version][PoshGallery_Version-shield]][PoshGallery_Version-url]
[![PoshGallery_Platforms][PoshGallery_Platforms-shield]][PoshGallery_Platforms-url]
[![PoshGallery_Downloads][PoshGallery_Downloads-shield]][PoshGallery_Downloads-url]
[![codeSize][codeSize-shield]][codeSize-url]

[![Contributors][contributors-shield]][contributors-url]
[![Forks][forks-shield]][forks-url]
[![Stargazers][stars-shield]][stars-url]
[![Issues][issues-shield]][issues-url]

[![GitHub_License][GitHub_License-shield]][GitHub_License-url]

<a name="readme-top"></a>

<!-- PROJECT LOGO -->
<br />
<div align="center">
  <a href="https://celerium.org">
    <img src="https://raw.githubusercontent.com/Celerium/Celerium.FanartTV/refs/heads/main/.github/images/PoSHGitHub_Celerium.FanartTV.png" alt="Logo">
  </a>

  <p align="center">
    <a href="https://www.powershellgallery.com/packages/Celerium.FanartTV" target="_blank">PowerShell Gallery</a>
    ·
    <a href="https://github.com/Celerium/Celerium.FanartTV/issues/new/choose" target="_blank">Report Bug</a>
    ·
    <a href="https://github.com/Celerium/Celerium.FanartTV/issues/new/choose" target="_blank">Request Feature</a>
  </p>
</div>

---

## Buy me a coffee

Whether you use this project, have learned something from it, or just like it, please consider supporting it by buying me a coffee, so I can dedicate more time on open-source projects like this :)

<a href="https://www.buymeacoffee.com/Celerium" target="_blank"><img src="https://www.buymeacoffee.com/assets/img/guidelines/download-assets-sm-2.svg" alt="Buy Me A Coffee" style="width:150px;height:50px;"></a>

## About The Project

The [Celerium.FanartTV](https://www.powershellgallery.com/packages/Celerium.FanartTV) PowerShell wrapper offers a way to read the images that the [Fanart.tv](https://fanart.tv/) API (v3.2) provides for movies, TV shows, & music artists, albums, & labels. This module serves to abstract away the details of interacting with Fanart.tv's API endpoints in such a way that is consistent with PowerShell nomenclature. This gives system administrators and PowerShell developers a convenient and familiar way of using Fanart.tv's API to create scripts, automation, and integrations.

- :book: **Celerium.FanartTV** project documentation can be found on [Github Pages](https://celerium.github.io/Celerium.FanartTV/)
- :book: Fanart.tv's REST API documentation can be found [here](https://api.fanart.tv/)

The Fanart.tv API is read-only, so every API function is a `Get-FanartTV*` function. Every endpoint is tracked in the [endpoints.csv](https://github.com/Celerium/Celerium.FanartTV/blob/main/docs/endpoints.csv) file.

- GET -> `Get-`

Additionally, PowerShell's `verb-noun` nomenclature is respected. Each noun is prefixed with `FanartTV` in an attempt to prevent naming problems.

For example, one might access the `/movies/{id}` API endpoint by running the following PowerShell command with the appropriate parameters:

```posh
Get-FanartTVMovie -ID 550
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Install

This module can be installed directly from the [PowerShell Gallery](https://www.powershellgallery.com/packages/Celerium.FanartTV) with the following command:

```posh
Install-Module -Name Celerium.FanartTV
```

- :information_source: This module supports Windows PowerShell 5.1 and PowerShell 7+ on Windows, Linux, & macOS. Every change is tested on all of them by the [CI workflow](https://github.com/Celerium/Celerium.FanartTV/blob/main/.github/workflows/ci.yml).
- :information_source: If PowerShellGet is unavailable, you can manually download the *main* branch and place the latest version of *Celerium.FanartTV* from the build folder into the *(default)* `C:\Program Files\WindowsPowerShell\Modules` folder.

**Celerium.FanartTV** project documentation can be found on [Github Pages](https://celerium.github.io/Celerium.FanartTV/)

- A full list of functions can be retrieved by running `Get-Command -Module Celerium.FanartTV`.
- Help info and a list of parameters can be found by running `Get-Help <command name>`, such as:

```posh
Get-Help Get-FanartTVMovie
Get-Help Get-FanartTVMovie -Full
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Initial Setup

After installing this module, you will need to configure your *API key(s)* that are used to talk with the Fanart.tv API.

1. [**optional**] Run `Add-FanartTVBaseURI`
   - By default, Fanart.tv's `https://webservice.fanart.tv/v3.2` uri is used & set when the module is imported
   - If you have your own API gateway or proxy, you can use `Add-FanartTVBaseURI -BaseURI https://myapi.gateway.example.org`, only `https` is supported. The API version (`-Version`, default `v3.2`) is appended unless the uri already ends with a version
   <br>

2. Run `Add-FanartTVAPIKey -ProjectKey '12345'` and\or `Add-FanartTVAPIKey -PersonalKey '67890'`
   - Fanart.tv API keys are created via the [Fanart.tv portal](https://fanart.tv/get-an-api-key/)
   - The project key is sent as the `api-key` header & the personal key is sent as the `client-key` header. When both keys are provided, the personal key determines the access tier
   - It will prompt you to enter your personal API key as a secure string if you do not specify a key
   <br>

3. [**optional**] Run `Test-FanartTVAPIKey`
   - Makes a single GET request to the `/movies/550` endpoint to validate the base uri & API keys
   <br>

4. [**optional**] Run `Export-FanartTVModuleSettings`
   - This will create a config file at `%UserProfile%\Celerium.FanartTV` that holds the *base uri* & *API key* information.
   - Next time you run `Import-Module -Name Celerium.FanartTV`, this configuration file will automatically be loaded.
   - :warning: Exporting module settings encrypts your API keys in a format that can **only be unencrypted by the user principal** that encrypted the secret. It makes use of .NET DPAPI, which for Windows uses reversible encrypted tied to your user principal. This means that you **cannot copy** your configuration file to another computer or user account and expect it to work.
   - :warning: However in Linux\Unix operating systems the secret keys are more obfuscated than encrypted so it is recommend to use environment variables or a more secure & cross-platform storage method.

**Environment variables** (recommended for CI\CD, Linux, & macOS) are loaded when the module is imported and take precedence over the configuration file:

```posh
$env:FANARTTV_BASE_URI      = 'https://webservice.fanart.tv/v3.2'  # Optional
$env:FANARTTV_PROJECT_KEY   = 'your-project-key'                   # A project and\or a personal key
$env:FANARTTV_PERSONAL_KEY  = 'your-personal-key'
Import-Module -Name Celerium.FanartTV
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Usage

Calling an API endpoint is as simple as running its `Get-FanartTV*` function.

```posh
# Images of a movie by TMDB ID or IMDB ID
Get-FanartTVMovie -ID 550
Get-FanartTVMovie -ID tt0137523

# Images of a TV show by TVDB ID
Get-FanartTVShow -ID 76703

# Images of a music artist, album (release group), or label by MusicBrainz ID
Get-FanartTVMusic -ImageType Artist -ID 20244d07-534f-4eff-b4d4-930878889970
Get-FanartTVMusic -ImageType Album -ID 70816f08-b7d1-4e77-817e-8c1426751de0

# Movies, TV shows, or music with new images since a date (by default the last 2 days)
Get-FanartTVLatest -ResourceType Movies -Date (Get-Date).AddHours(-12)
```

Each `Get-FanartTV*` function returns the data that Fanart.tv's API provides. Example scripts can be found in the [examples](https://github.com/Celerium/Celerium.FanartTV/tree/main/examples) folder of this repository.

### Supported functions

| API Resource    | Endpoint                                                  | Function             |
|-----------------|-----------------------------------------------------------|----------------------|
| Movies          | `/movies/{id}`                                            | Get-FanartTVMovie    |
| TV Shows        | `/tv/{id}`                                                | Get-FanartTVShow     |
| Music           | `/music/{id}`, `/music/albums/{id}`, `/music/labels/{id}` | Get-FanartTVMusic    |
| Latest          | `/movies/latest`, `/tv/latest`, `/music/latest`           | Get-FanartTVLatest   |

Fanart.tv does not publish a downloadable OpenAPI spec, so the functions are written by hand.

### Upgrading from 1.x

Version 2.0.0 aligns the module with the other Celerium modules, which changes some behavior:

- A failed request (such as `404 Movie not found` or `401 Unauthorized`) now throws a terminating error instead of writing a non-terminating error & returning an empty object. Use `try` \ `catch` to handle errors
- Requests that are rate limited (429) or fail with a temporary server error (502, 503, 504) are retried up to 3 times
- `Add-FanartTVAPIKey` replaces both keys, a key that is not defined is removed. Use `Add-FanartTVAPIKey -PersonalKey <key> -ProjectKey <key>` to set both keys. A piped value is now only used as the project key
- `Add-FanartTVBaseURI` only accepts `https` uris & does not add the API version twice (a 1.x configuration file added `/v3.2` twice)
- `ConvertTo-FanartTVQueryString` returns the query string without the leading `?`
- `Get-FanartTVLatest -Date` is a `[datetime]`, strings such as `'2026-02-01'` still work
- The module settings parameters `-FanartTVConfPath`, `-FanartTVConfFile`, & `-OpenConfFile` still work as aliases of `-FanartTVConfigPath`, `-FanartTVConfigFile`, & `-OpenConfigFile`
- New: `Test-FanartTVAPIKey`, environment variables, `-ClientKey` \ `-ApiKey` aliases & SecureString parameters for `Add-FanartTVAPIKey`

### Development

The module is built from the files in this repository with the scripts in the [build](https://github.com/Celerium/Celerium.FanartTV/tree/main/build) folder. The same steps are run by the GitHub Actions workflows in [.github/workflows](https://github.com/Celerium/Celerium.FanartTV/tree/main/.github/workflows).

|Script                      |Description                                                                                   |
|----------------------------|----------------------------------------------------------------------------------------------|
|Install-Prerequisites.ps1   |Installs the latest ModuleBuilder, Pester, Microsoft.PowerShell.PlatyPS, & PSScriptAnalyzer   |
|New-Command.ps1             |Scaffolds a new public or private function with its help & manifest entries                   |
|Invoke-ModuleBuild.ps1      |Builds the module into `build/Celerium.FanartTV/<version>`                                    |
|Invoke-PesterTests.ps1      |Runs the Pester tests against the source or built module                                      |
|Invoke-HelpContent.ps1      |Regenerates the GitHub pages documentation in `docs` with Microsoft.PowerShell.PlatyPS        |
|Publish-CeleriumModule.ps1  |Publishes the built module to the PowerShell Gallery                                          |

```posh
./build/Install-Prerequisites.ps1
./build/Invoke-PesterTests.ps1 -Version 2.0.0 -BuildTarget notBuilt
./build/Invoke-ModuleBuild.ps1 -Version 2.0.0
./build/Invoke-PesterTests.ps1 -Version 2.0.0 -BuildTarget built
./build/Invoke-HelpContent.ps1
```

**Live tests** make a few real, read-only GET requests. They are excluded unless an API key environment variable is set and the `Live` tag is included:

```posh
$env:FANARTTV_PROJECT_KEY   = 'your-project-key'
./build/Invoke-PesterTests.ps1 -Version 2.0.0 -BuildTarget built -IncludeTag Live -ExcludeTag Online
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

## Contributing

Contributions are what makes the open-source community such an amazing place to learn, inspire, and create. Any contributions you make are **greatly appreciated**.

If you have a suggestion that would make this better, please fork the repo and create a pull request. You can also simply open an issue with the tag "enhancement".
Don't forget to give the project a star! Thanks again!

See the [CONTRIBUTING](https://github.com/Celerium/Celerium.FanartTV/blob/main/.github/CONTRIBUTING.md) guide for more information about contributing.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## License

Distributed under the MIT license. See [LICENSE](https://github.com/Celerium/Celerium.FanartTV/blob/main/LICENSE) for more information.

[![GitHub_License][GitHub_License-shield]][GitHub_License-url]

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- MARKDOWN LINKS & IMAGES -->
<!-- https://www.markdownguide.org/basic-syntax/#reference-style-links -->

[CI-shield]:                        https://img.shields.io/github/actions/workflow/status/Celerium/Celerium.FanartTV/ci.yml?style=for-the-badge&label=CI
[CI-url]:                           https://github.com/Celerium/Celerium.FanartTV/actions/workflows/ci.yml

[GitHub_Pages-shield]:              https://img.shields.io/github/actions/workflow/status/celerium/Celerium.FanartTV/pages%2Fpages-build-deployment?style=for-the-badge&label=GitHub%20Pages
[GitHub_Pages-url]:                 https://github.com/Celerium/Celerium.FanartTV/actions/workflows/pages/pages-build-deployment

[GitHub_License-shield]:            https://img.shields.io/github/license/celerium/Celerium.FanartTV?style=for-the-badge
[GitHub_License-url]:               https://github.com/Celerium/Celerium.FanartTV/blob/main/LICENSE

[PoshGallery_Version-shield]:       https://img.shields.io/powershellgallery/v/Celerium.FanartTV?include_prereleases&style=for-the-badge
[PoshGallery_Version-url]:          https://www.powershellgallery.com/packages/Celerium.FanartTV

[PoshGallery_Platforms-shield]:     https://img.shields.io/powershellgallery/p/Celerium.FanartTV?style=for-the-badge
[PoshGallery_Platforms-url]:        https://www.powershellgallery.com/packages/Celerium.FanartTV

[PoshGallery_Downloads-shield]:     https://img.shields.io/powershellgallery/dt/Celerium.FanartTV?style=for-the-badge
[PoshGallery_Downloads-url]:        https://www.powershellgallery.com/packages/Celerium.FanartTV

[codeSize-shield]:                  https://img.shields.io/github/repo-size/celerium/Celerium.FanartTV?style=for-the-badge
[codeSize-url]:                     https://github.com/Celerium/Celerium.FanartTV

[contributors-shield]:              https://img.shields.io/github/contributors/celerium/Celerium.FanartTV?style=for-the-badge
[contributors-url]:                 https://github.com/Celerium/Celerium.FanartTV/graphs/contributors

[forks-shield]:                     https://img.shields.io/github/forks/celerium/Celerium.FanartTV?style=for-the-badge
[forks-url]:                        https://github.com/Celerium/Celerium.FanartTV/network/members

[stars-shield]:                     https://img.shields.io/github/stars/celerium/Celerium.FanartTV?style=for-the-badge
[stars-url]:                        https://github.com/Celerium/Celerium.FanartTV/stargazers

[issues-shield]:                    https://img.shields.io/github/issues/Celerium/Celerium.FanartTV?style=for-the-badge
[issues-url]:                       https://github.com/Celerium/Celerium.FanartTV/issues
