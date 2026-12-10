<#PSScriptInfo
.VERSION 2026.12
.GUID b5a367ce-acfd-4980-a0dc-44d8a818aa38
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
Know how many guests you have.
url: https://learn.microsoft.com/entra/id-governance/manage-guest-access-with-access-reviews
#>
<#
.SYNOPSIS
Know how many guests you have (EID-005)
.DESCRIPTION
Guests are easy to add and rarely removed. This counts guest accounts.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: User.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-005.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-005" @args; return }
$script:checks["EID-005"] = { $guest = @(Get-Data usersbasic | Where-Object { $_.userType -eq "Guest" }); New-Result "Review" "$($guest.Count) guest accounts, $(@($guest | Where-Object { $_.accountEnabled }).Count) enabled. Clean them up with EID-036, EID-047 and EID-127." }
