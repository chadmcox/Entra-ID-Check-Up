<#PSScriptInfo
.VERSION 2026.12
.GUID eb93f7ca-c5ee-408e-a1a9-e2b396150d42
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
Limit apps that can add credentials to other apps.
url: https://learn.microsoft.com/entra/architecture/security-operations-applications
#>
<#
.SYNOPSIS
Limit apps that can add credentials to other apps (EID-210)
.DESCRIPTION
Application.ReadWrite.All lets an app add a secret to a more powerful app and use it. This lists those apps, their owners and members of roles that can do the same.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Application.Read.All GroupMember.Read.All RoleEligibilitySchedule.Read.Directory RoleManagement.Read.Directory User.Read.All User.ReadBasic.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-210.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-210" @args; return }
$script:checks["EID-210"] = { Test-None (Get-PathHolder "^Application\.ReadWrite\.All$" "158c047a-c907-4556-b7ef-446551a6b5f7", "9b895d92-2cd3-44c7-9d02-a6ac2d5ea5c3", "d29b2b05-8046-44ba-8758-1e26182fcf32", "4ba39ca4-527c-499a-b93d-d9b492c50246", "62e90394-69f5-4237-9190-012177145e10", "c4e39bd9-1100-46d3-8c65-fb160da0071f", "7be44c8a-adaf-4e2a-84d6-ab2649e08a13") "Review" }
