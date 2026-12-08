@{
    RootModule        = 'EntraIDCheckup.psm1'
    ModuleVersion     = '0.1.0'
    GUID              = '5356b0a4-b89d-40ee-a590-3f974c21ead7'
    Author            = 'Chad Cox'
    Description       = 'Read-only security and operational checkup for Microsoft Entra ID.'
    PowerShellVersion = '5.1'
    RequiredModules   = @('Microsoft.Graph.Authentication')
    FunctionsToExport = @('Invoke-EntraIDCheckup', 'Get-EntraIDCheck')
    CmdletsToExport   = @()
    VariablesToExport = @()
    AliasesToExport   = @()
    PrivateData       = @{ PSData = @{
        Tags       = @('Entra', 'EntraID', 'Security', 'MicrosoftGraph')
        LicenseUri = 'https://github.com/chadmcox/Entra-ID-Check-Up/blob/main/LICENSE'
        ProjectUri = 'https://github.com/chadmcox/Entra-ID-Check-Up'
    } }
}
