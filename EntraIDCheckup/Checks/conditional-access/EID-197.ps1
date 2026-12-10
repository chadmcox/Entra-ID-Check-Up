<#PSScriptInfo
.VERSION 2026.12
.GUID b30cf0b7-5f2d-444b-849e-c22f55393f68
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
Review members of exclusion groups regularly.
url: https://learn.microsoft.com/entra/id-governance/access-reviews-overview
#>
<#
.SYNOPSIS
Review members of exclusion groups regularly (EID-197)
.DESCRIPTION
Exclusion groups bypass controls and tend to grow.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: AccessReview.Read.All, Group.Read.All, Policy.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-197.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-197" @args; return }
$script:checks["EID-197"] = {
    $groups = @(Get-ExclusionGroup)
    # Only recurring, unfinished reviews of the full membership count: /groups/{id}/members or /transitiveMembers,
    # or ./members under an instance scope of that one group. A guest-only filter adds text after members, so it does not match.
    # An inactive-users review uses the same query with inactiveDuration, so it is left out by type.
    $review = @(Get-Data reviews | Where-Object { $_.settings.recurrence.pattern.type -and $_.status -ne "Completed" -and -not $_.scope.inactiveDuration -and $_.scope.'@odata.type' -notmatch "InactiveUsers" })
    Test-None ($groups | Where-Object {
        $id = $_.id
        -not ($review | Where-Object { $_.scope.query -match "^/groups/$id/(members|transitiveMembers)$" -or ($_.scope.query -match "^\./(members|transitiveMembers)$" -and $_.instanceEnumerationScope.query -eq "/groups/$id") })
    })
}
