<#PSScriptInfo
.VERSION 2026.12
.GUID 1f9e3597-efa6-4c4b-85e2-f07b0f772dcf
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
Turn on Privileged Identity Management alerts.
url: https://learn.microsoft.com/entra/id-governance/privileged-identity-management/pim-how-to-configure-security-alerts
#>
<#
.SYNOPSIS
Turn on Privileged Identity Management alerts (EID-067)
.DESCRIPTION
Alerts surface role changes made outside the expected process. This lists PIM alerts that are turned off.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: RoleManagementAlert.Read.Directory; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-067.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-067" @args; return }
$script:checks["EID-067"] = {
    $config = @(Get-Data alertconfigs)
    if (-not $config.Count) { return New-Result "Review" "No PIM alert settings returned. PIM alerts need Entra ID P2." }
    Test-None ($config | Where-Object { -not $_.isEnabled } | ForEach-Object { $_.alertDefinitionId })
}
