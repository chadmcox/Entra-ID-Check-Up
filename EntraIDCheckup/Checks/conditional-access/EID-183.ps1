<#PSScriptInfo
.VERSION 2026.12
.GUID d1a0bcbc-105c-43db-b47f-4e6403fd3458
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
Stop risky sign-ins registering MFA methods.
url: https://learn.microsoft.com/entra/identity/conditional-access/policy-all-users-security-info-registration
#>
<#
.SYNOPSIS
Stop risky sign-ins registering MFA methods (EID-183)
.DESCRIPTION
Attackers register their own methods to keep access.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Policy.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-183.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-183" @args; return }
$script:checks["EID-183"] = { Test-Policy { (Test-AllUsers $_) -and (Test-Grant $_ "block") -and $_.conditions.applications.includeUserActions -contains "urn:user:registersecurityinfo" -and $_.conditions.signInRiskLevels -contains "high" -and $_.conditions.signInRiskLevels -contains "medium" } }
