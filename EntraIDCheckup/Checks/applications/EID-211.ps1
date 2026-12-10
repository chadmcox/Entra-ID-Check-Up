<#PSScriptInfo
.VERSION 2026.12
.GUID 2042aa90-aad5-487c-a816-586a58d72f1c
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
Limit apps that can grant roles or permissions.
url: https://learn.microsoft.com/entra/architecture/security-operations-applications
#>
<#
.SYNOPSIS
Limit apps that can grant roles or permissions (EID-211)
.DESCRIPTION
These permissions are a direct path to Global Administrator. This lists those apps, their owners and members of roles that can do the same.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Application.Read.All GroupMember.Read.All RoleEligibilitySchedule.Read.Directory RoleManagement.Read.Directory User.Read.All User.ReadBasic.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-211.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-211" @args; return }
$script:checks["EID-211"] = { Test-None (Get-PathHolder "^(AppRoleAssignment\.ReadWrite\.All|RoleManagement\.ReadWrite\.Directory)$" "62e90394-69f5-4237-9190-012177145e10", "4ba39ca4-527c-499a-b93d-d9b492c50246", "e00e864a-17c5-4a4b-9c06-f5b95a8d5bd8", "9360feb5-f418-4baa-8175-e2a00bac4301", "d29b2b05-8046-44ba-8758-1e26182fcf32", "9b895d92-2cd3-44c7-9d02-a6ac2d5ea5c3", "e8611ab8-c189-46e8-94e1-60213ab1f814", "158c047a-c907-4556-b7ef-446551a6b5f7", "8ac3fc64-6eca-42ea-9e69-59f4c7b60eb2", "45d8d3c5-c802-45c6-b32a-1d70b5e1e86e") "Review" }
