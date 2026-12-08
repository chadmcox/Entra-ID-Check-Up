<#PSScriptInfo
.VERSION 2026.12
.GUID fa96bcb7-3f32-4e0b-b844-873c2269c3d3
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
Protect Copilot with MFA and device compliance.
url: https://learn.microsoft.com/copilot/plan/security-microsoft-copilot
#>
<#
.SYNOPSIS
Protect Copilot with MFA and device compliance (EID-209)
.DESCRIPTION
Copilot can surface anything the user can reach.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Policy.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-209.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-209" @args; return }
$script:checks["EID-209"] = { New-Result "Review" "Confirm MFA and compliant device policies reach the Copilot apps in use. $(@(Get-Policy | Where-Object { (Test-AllUsers $_) -and (Test-AllApps $_) -and (Test-Grant $_ 'compliantDevice') }).Count) all-user, all-app compliant-device policies found." }
