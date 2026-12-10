# Publishing to the PowerShell Gallery

**Status:** not published. This is a checklist. Nothing here has been run against the Gallery.

## Before the first release

1. **Run it against a real tenant.** The module has only run against fake Graph data. Run `Invoke-EntraIDCheckup` against a test tenant and read `report.html`.
2. **Check the name is free.** Run `Find-PSResource -Name EntraIDCheckup -Repository PSGallery`. If it returns a package, pick another name and change the folder, `.psd1`, `.psm1` and README.
3. **Review the manifest.** `EntraIDCheckup/EntraIDCheckup.psd1` holds `ModuleVersion`, `GUID`, `Description`, `Tags`, `ReleaseNotes` and the license and project links. Keep the GUID once published.
4. **Confirm CI passes.** `.github/workflows/test-module.yml` checks the manifest, runs PSScriptAnalyzer (errors only) and runs the module against fake data.
5. **Check the folder for tenant data.** The module folder must hold only code, `catalog.csv` and `report-template.html`. No run folders, no results.

## Publish

1. Sign in at [powershellgallery.com](https://www.powershellgallery.com) and create an API key scoped to this package. Treat it as a secret: never put it in the repo.
2. Dry run, then publish:

```powershell
Publish-PSResource -Path .\EntraIDCheckup -Repository PSGallery -ApiKey <your API key> -WhatIf
Publish-PSResource -Path .\EntraIDCheckup -Repository PSGallery -ApiKey <your API key>
```

3. Test the install on a clean machine: `Install-PSResource EntraIDCheckup -Scope CurrentUser`, then `Get-EntraIDCheck`.
4. Tag the release in GitHub with the same version number.

## Each later release

Raise `ModuleVersion` (the Gallery rejects a repeat), update `ReleaseNotes`, change the `.VERSION` in each script header you changed, and run the CI checks first.

## Things to know

- The module uses Graph beta, which [Microsoft doesn't support for production use](https://learn.microsoft.com/graph/versioning-and-support). Say so in the Gallery description.
- Gallery packages are public. A published version can be unlisted but not deleted.
- Only `Microsoft.Graph.Authentication` is required. The Gallery installs it as a dependency.
