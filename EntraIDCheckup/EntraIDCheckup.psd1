@{
    RootModule        = 'EntraIDCheckup.psm1'
    ModuleVersion     = '0.1.0'
    GUID              = '5356b0a4-b89d-40ee-a590-3f974c21ead7'
    Author            = 'Chad Cox'
    Copyright         = '(c) Chad Cox. MIT License. Sample code, provided as is.'
    Description       = 'Read-only security and operational checkup for Microsoft Entra ID.'
    PowerShellVersion = '5.1'
    CompatiblePSEditions = @('Desktop', 'Core')
    RequiredModules   = @('Microsoft.Graph.Authentication')
    FunctionsToExport = @('Invoke-EntraIDCheckup', 'Get-EntraIDCheck')
    CmdletsToExport   = @()
    VariablesToExport = @()
    AliasesToExport   = @()
    PrivateData       = @{ PSData = @{
        Tags       = @('Entra', 'EntraID', 'Security', 'MicrosoftGraph', 'Assessment', 'ConditionalAccess', 'ZeroTrust')
        LicenseUri = 'https://github.com/chadmcox/Entra-ID-Check-Up/blob/main/LICENSE'
        ProjectUri = 'https://github.com/chadmcox/Entra-ID-Check-Up'
        ReleaseNotes = 'First release. 274 checks, 234 automated. Read-only. Uses Microsoft Graph beta.'
    } }
}
