<#PSScriptInfo
.VERSION 2026.12
.GUID b89c0525-80bb-474c-87ca-304264b294ee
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
Keep the Conditional Access policy set manageable.
url: https://learn.microsoft.com/entra/identity/conditional-access/plan-conditional-access
#>
<#
.SYNOPSIS
Keep the Conditional Access policy set manageable (EID-130)
.DESCRIPTION
Very large policy sets are hard to reason about and Microsoft Entra allows at most 240 policies per tenant in any state. This fails above 150 enabled policies or at 200 or more in total.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Policy.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-130.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-130" @args; return }
$script:checks["EID-130"] = { $total = @(Get-Data ca).Count; $enabled = @(Get-Policy).Count; Test-Pass ($enabled -le 150 -and $total -lt 200) "$enabled enabled policies, $total in total (any state). The tenant limit is 240 policies in any state." }
