<#PSScriptInfo
.VERSION 2026.12
.GUID 16c33853-7d54-409c-a0c5-d9ca4cae615f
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
Reduce high-impact delegated permissions.
url: https://learn.microsoft.com/entra/identity/enterprise-apps/manage-application-permissions
#>
<#
.SYNOPSIS
Reduce high-impact delegated permissions (EID-043)
.DESCRIPTION
Permissions that change directory, role, app or mail data can be used for takeover or data theft.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Application.Read.All, Directory.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-043.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-043" @args; return }
$script:checks["EID-043"] = { Test-None (Get-SpName (Get-Grant -Scope "(^| )(AppRoleAssignment\.ReadWrite\.All|RoleManagement\.ReadWrite\.Directory|User\.Read\.All|Group\.ReadWrite\.All|Directory\.ReadWrite\.All|Directory\.AccessAsUser\.All|Policy\.ReadWrite\.ConditionalAccess|PrivilegedAccess\.ReadWrite\.AzureAD|Member\.Read\.Hidden|Application\.ReadWrite\.All|user_impersonation|Mail\.(Read|ReadWrite|Send))( |$)").clientId) "Review" }
