<#PSScriptInfo
.VERSION 2026.12
.GUID b51c32fe-2a47-45da-b849-487e1286f04d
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
Require phishing-resistant MFA for admin portals.
url: https://learn.microsoft.com/entra/identity/conditional-access/policy-admin-phish-resistant-mfa
#>
<#
.SYNOPSIS
Require phishing-resistant MFA for admin portals (EID-135)
.DESCRIPTION
Portal access is where stolen sessions do the most damage.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Policy.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-135.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-135" @args; return }
$script:checks["EID-135"] = { Test-Policy { (Test-AllUsers $_) -and (Test-Strong $_) -and ((Test-AllApps $_) -or $_.conditions.applications.includeApplications -contains "MicrosoftAdminPortals") -and $_.conditions.applications.excludeApplications -notcontains "MicrosoftAdminPortals" -and (Test-NoRisk $_) } }
