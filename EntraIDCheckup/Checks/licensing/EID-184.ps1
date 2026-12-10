<#PSScriptInfo
.VERSION 2026.12
.GUID b918f8c3-ac15-4ada-bc99-c1e238fea79d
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
License admins for ID Protection and PIM.
url: https://learn.microsoft.com/entra/fundamentals/licensing
#>
<#
.SYNOPSIS
License admins for ID Protection and PIM (EID-184)
.DESCRIPTION
Risk detection and just-in-time access need licensing for the users covered. This lists critical-role users with no Entra ID P2 plan.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: GroupMember.Read.All, LicenseAssignment.Read.All, RoleEligibilitySchedule.Read.Directory, RoleManagement.Read.Directory, User.Read.All, User.ReadBasic.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-184.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-184" @args; return }
$script:checks["EID-184"] = {
    # Per user: a license whose Entra ID P2 plan isn't disabled. Group-assigned licenses show in assignedLicenses too.
    $p2 = @(Get-Data skus | Where-Object { $_.servicePlans.servicePlanName -contains "AAD_PREMIUM_P2" })
    Test-None (Get-RoleUser | Where-Object {
        -not ($_.assignedLicenses | Where-Object { $l = $_; $sku = $p2 | Where-Object { $_.skuId -eq $l.skuId }; $sku -and (($sku.servicePlans | Where-Object { $_.servicePlanName -eq "AAD_PREMIUM_P2" }).servicePlanId -notin $l.disabledPlans) })
    })
}
