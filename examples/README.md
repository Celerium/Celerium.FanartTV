<h1 align="center">
  <br>
  <a href="http://Celerium.org"><img src="https://raw.githubusercontent.com/Celerium/Celerium.FanartTV/refs/heads/main/.github/images/PoSHGallery_Celerium.FanartTV.png" alt="_CeleriumDemo" width="200"></a>
  <br>
  Celerium.FanartTV_Examples
  <br>
</h1>

---

## Examples

- :book: Project documentation can be found on [Github Pages](https://celerium.github.io/Celerium.FanartTV/)
- :book: Fanart.tv's REST API documentation can be found [here](https://api.fanart.tv/)

Every example only uses read-only (GET) requests and needs version 2.0.0 or later of the module.

|Script                                                              |Description                                                                  |
|--------------------------------------------------------------------|-----------------------------------------------------------------------------|
|[Get-FanartTVMovieArtExample.ps1](Get-FanartTVMovieArtExample.ps1)  |Returns the best rated image of each image type of one or more movies        |

```posh
# The API keys can also come from Export-FanartTVModuleSettings or the FANARTTV_* environment variables
.\Get-FanartTVMovieArtExample.ps1 -ID 550, tt0133093 -ProjectKey (Read-Host -AsSecureString) -Verbose
```

:warning: Please note that the following examples are provided **"AS IS"** and only serve as a proof of concept to show possible uses of the [Celerium.FanartTV](https://github.com/Celerium/Celerium.FanartTV) PowerShell wrapper

---

## Buy me a coffee

Whether you use this project, have learned something from it, or just like it, please consider supporting it by buying me a coffee, so I can dedicate more time on open-source projects like this :)

<a href="https://www.buymeacoffee.com/Celerium" target="_blank"><img src="https://www.buymeacoffee.com/assets/img/guidelines/download-assets-sm-2.svg" alt="Buy Me A Coffee" style="width:150px;height:50px;"></a>
