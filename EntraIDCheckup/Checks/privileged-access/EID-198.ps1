<#PSScriptInfo
.VERSION 2026.12
.GUID 61baee78-4108-4023-a1cc-f0721db88b0c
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
Review admin role holders regularly.
url: https://learn.microsoft.com/entra/id-governance/access-reviews-overview
#>
<#
.SYNOPSIS
Review admin role holders regularly (EID-198)
.DESCRIPTION
Role access accumulates over time. This needs a recurring access review that names each critical role.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: AccessReview.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-198.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-198" @args; return }
$script:checks["EID-198"] = {
    # A recurring, unfinished review whose scope names the role.
    $review = @(Get-Data reviews | Where-Object { $_.settings.recurrence.pattern.type -and $_.status -ne "Completed" })
    Test-None ($script:criticalRoles.Keys | Where-Object { $role = $_; -not ($review | Where-Object { (ConvertTo-Json -InputObject @($_.scope, $_.instanceEnumerationScope) -Depth 10 -Compress) -match $role }) } | ForEach-Object { $script:criticalRoles[$_] })
}
