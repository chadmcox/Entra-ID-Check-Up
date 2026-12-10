<#PSScriptInfo
.VERSION 2026.12
.GUID 473d6841-ef78-4937-972b-34e19532b820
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
Limit apps that can change group membership.
url: https://learn.microsoft.com/entra/architecture/security-operations-applications
#>
<#
.SYNOPSIS
Limit apps that can change group membership (EID-212)
.DESCRIPTION
Group changes can grant access and roles. This lists those apps, their owners and members of roles that can do the same.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Application.Read.All GroupMember.Read.All RoleEligibilitySchedule.Read.Directory RoleManagement.Read.Directory User.Read.All User.ReadBasic.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-212.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-212" @args; return }
$script:checks["EID-212"] = { Test-None (Get-PathHolder "^(Group|GroupMember)\.ReadWrite\.All$" "810a2642-a034-447f-a5e8-41beaa378541", "11451d60-acb2-45eb-a7d6-43d0f0125c13", "45d8d3c5-c802-45c6-b32a-1d70b5e1e86e", "744ec460-397e-42ad-a462-8b3f9747a02c", "b5a8dcf3-09d5-43a9-a639-8e29ef291470", "fdd7a751-b60b-444a-984c-02652fe8fa1c", "69091246-20e8-4a56-aa4d-066075b2a7a8", "f28a1f50-f6e7-4571-818b-6a12f2af6b6c", "29232cdf-9323-42fd-ade2-1d097af3e4de", "9360feb5-f418-4baa-8175-e2a00bac4301", "fe930be7-5e62-47db-91af-98c3a49a38b1", "62e90394-69f5-4237-9190-012177145e10") "Review" }
