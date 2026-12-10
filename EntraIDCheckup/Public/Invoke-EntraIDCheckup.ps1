<#PSScriptInfo
.VERSION 2026.12
.GUID 83b58b62-e890-441d-b874-d0f0be59b5c9
.AUTHOR Chad Cox
    https://blogs.technet.microsoft.com/chadcox/
    https://github.com/chadmcox
.COMPANYNAME
.COPYRIGHT This Sample Code is provided for the purpose of illustration only and is not
intended to be used in a production environment.  THIS SAMPLE CODE AND ANY
RELATED INFORMATION ARE PROVIDED "AS IS" WITHOUT WARRANTY OF ANY KIND, EITHER
EXPRESSED OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE IMPLIED WARRANTIES OF
MERCHANTABILITY AND/OR FITNESS FOR A PARTICULAR PURPOSE.  We grant You a
nonexclusive, royalty-free right to use and modify the Sample Code and to
reproduce and distribute the object code form of the Sample Code, provided
that You agree: (i) to not use Our name, logo, or trademarks to market Your
software product in which the Sample Code is embedded; (ii) to include a valid
copyright notice on Your software product in which the Sample Code is embedded;
and (iii) to indemnify, hold harmless, and defend Us and Our suppliers from and
against any claims or lawsuits, including attorneys` fees, that arise or result
from the use or distribution of the Sample Code..
.description
Runs a read-only Microsoft Entra ID checkup and writes CSV and HTML results.
url: Microsoft Graph authentication commands - https://learn.microsoft.com/powershell/microsoftgraph/authentication-commands
#>
function Invoke-EntraIDCheckup {
    <#
    .SYNOPSIS
        Read-only Microsoft Entra ID checkup.
    .DESCRIPTION
        Reads each Graph dataset once (beta endpoint, all pages), runs the checks in catalog.csv and writes CSV and HTML.
        Status values: Pass, Fail, Review (a person must decide), Manual (not automated), Skipped, Error (data not read).
        A failed read is always Error, never Pass. Makes no changes.
        The output names accounts and weaknesses. Keep it out of source control.
    .NOTES
        Module: Microsoft.Graph.Authentication
        Graph scopes: read-only, and only those the selected checks need (Scopes column of catalog.csv).
        Entra role: Global Reader covers most reads. Not verified for every call.
        Uses the Graph beta endpoint, which Microsoft doesn't support for production use.
        Resume: run the same command with the same -RunPath. Delete the data folder when finished.
    .EXAMPLE
        Invoke-EntraIDCheckup -Environment Global -RunPath C:\Temp\Checkup
    .EXAMPLE
        Invoke-EntraIDCheckup -Environment USGov -Object cross-tenant-access
    .EXAMPLE
        Invoke-EntraIDCheckup -Environment Global -SkipIdentityProtection -SkipAgentIdentity
    #>
    [CmdletBinding()]
    param(
        [string]$RunPath = ".\entra-checkup-run",   # rerun with the same folder to resume
        [int]$StaleDays = 90,
        [int]$MaxGlobalAdmins = 4,
        [string[]]$EmergencyAccountId = @(),
        [string[]]$ApprovedPartnerTenantId = @(),
        [string[]]$CheckId,
        [string[]]$Object,                          # folder names under Checks
        [ValidateSet("Global", "USGov", "USGovDoD")]
        [string]$Environment,                       # asked for when empty; GCC uses Global
        [string]$TenantId,
        # -ClientId alone: your own app registration. With -CertificateThumbprint: unattended app-only run.
        [string]$ClientId,
        [string]$CertificateThumbprint,
        # Optional parts: each needs extra licensing, consent or both.
        [switch]$SkipSignInData,           # sign-in, audit and registration reports (Entra ID P1)
        [switch]$SkipIdentityProtection,   # risk data (Entra ID P2 or Workload ID)
        [switch]$SkipGovernance,           # access reviews, recommendations, Secure Score
        [switch]$SkipAgentIdentity         # agent identities and blueprints
    )

    $ErrorActionPreference = "Stop"

    $script:skippedScope = @(
        if ($SkipSignInData) { "AuditLog.Read.All", "Reports.Read.All" }
        if ($SkipIdentityProtection) { "IdentityRiskyUser.Read.All", "IdentityRiskEvent.Read.All", "IdentityRiskyServicePrincipal.Read.All" }
        if ($SkipGovernance) { "AccessReview.Read.All", "DirectoryRecommendations.Read.All", "SecurityEvents.Read.All" }
        if ($SkipAgentIdentity) { "AgentIdentity.Read.All", "AgentIdentityBlueprint.Read.All", "AgentIdentityBlueprintPrincipal.Read.All" }
    )

    # Choose the checks first, so sign-in asks only for what they need.
    $root = Join-Path $script:moduleRoot "Checks"
    # One file per check. -Object limits the run to one or more folders under Checks.
    $folders = if ($Object) { $Object | ForEach-Object { Join-Path $root $_ } } else { $root }
    $files = @(Get-ChildItem -Path $folders -Filter "*.ps1" -Recurse)
    $selected = @($files | ForEach-Object { $_.BaseName })
    $catalog = @(Import-Csv -Path (Join-Path $script:moduleRoot "catalog.csv") |
        Where-Object { (-not $CheckId -or $_.Id -in $CheckId) -and (-not $Object -or $_.Id -in $selected) })
    if (-not $catalog) { throw "No check matches -CheckId or -Object." }

    $Environment = Select-Cloud   # an invalid answer fails the ValidateSet and stops here
    $connect = @{ Environment = $Environment; NoWelcome = $true }
    if ($TenantId) { $connect.TenantId = $TenantId }
    if ($ClientId) { $connect.ClientId = $ClientId }
    if ($CertificateThumbprint) { $connect.CertificateThumbprint = $CertificateThumbprint }
    else {
        $connect.Scopes = @("Organization.Read.All") + @($catalog | ForEach-Object {
            $needed = @($_.Scopes -split " " | Where-Object { $_ })
            # A check that any switch skips asks for nothing.
            if (-not ($needed | Where-Object { $_ -in $script:skippedScope }) -and (-not $_.Clouds -or $_.Clouds -eq $Environment)) { $needed }
        }) | Sort-Object -Unique
    }
    Connect-MgGraph @connect
    $graph = (Get-MgEnvironment -Name $Environment).GraphEndpoint

    # A single check run without -RunPath gets a new folder, so it never returns an old saved result.
    $oneOff = $CheckId -and -not $PSBoundParameters.ContainsKey("RunPath")
    if ($oneOff) { $RunPath = Join-Path ([System.IO.Path]::GetTempPath()) "entra-check-$(Get-Date -Format yyyyMMdd-HHmmssfff)" }
    $RunPath = (New-Item -ItemType Directory -Path $RunPath -Force).FullName
    $dataPath = (New-Item -ItemType Directory -Path (Join-Path $RunPath "data") -Force).FullName
    $resultPath = (New-Item -ItemType Directory -Path (Join-Path $RunPath "results") -Force).FullName

    # A run folder belongs to one tenant.
    $tenantFile = Join-Path $RunPath "tenant.txt"
    $tenant = (Invoke-MgGraphRequest -Method GET -Uri "$graph/beta/organization?`$select=id" -OutputType PSObject).value[0].id
    if ((Test-Path $tenantFile) -and (Get-Content $tenantFile) -ne $tenant) { throw "This run folder belongs to another tenant. Use a new -RunPath." }
    Set-Content -Path $tenantFile -Value $tenant

    # Fresh state for every run: the module stays loaded between runs.
    $script:base = "$graph/beta"
    $script:cache = @{}
    $script:failure = @{}
    $script:resourceSp = @{}
    $script:resourceAssigned = @{}
    $script:groupUsers = @{}
    $script:roleName = $null
    $script:checks = @{}
    $files | ForEach-Object { . $_.FullName }

    $results = @($catalog | Invoke-Check)

    $results | Export-Csv -Path (Join-Path $RunPath "results.csv") -NoTypeInformation -Encoding UTF8 -WarningAction SilentlyContinue   # switch is needed on 5.1, warns on 7.7
    $json = (ConvertTo-Json -InputObject $results -Depth 5 -Compress).Replace("<", "\u003c")
    (Get-Content -Path (Join-Path $script:moduleRoot "report-template.html") -Raw).Replace("__DATA__", $json).Replace("__RUNDATE__", (Get-Date -Format "yyyy-MM-dd HH:mm")) |
        Set-Content -Path (Join-Path $RunPath "report.html") -Encoding UTF8
    if ($oneOff) { Remove-Item -Path $dataPath -Recurse -Force; $results | Format-List Id, Severity, Title, Status, Evidence, Action, Reference }
    else { $results | Group-Object Status -NoElement | Sort-Object Name }
    Write-Host "Report: $(Join-Path $RunPath 'report.html')"
}
