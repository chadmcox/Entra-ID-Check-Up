<#PSScriptInfo
.VERSION 2026.12
.GUID 6ab4b472-aed2-4218-8ccf-42d1cbd78731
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
Review guest access regularly.
url: https://learn.microsoft.com/entra/id-governance/access-reviews-overview
#>
<#
.SYNOPSIS
Review guest access regularly (EID-199)
.DESCRIPTION
Guests rarely tell you when they're finished. This needs a recurring access review of inactive guests.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: AccessReview.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-199.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-199" @args; return }
$script:checks["EID-199"] = {
    # A recurring, unfinished review of inactive guest users.
    $found = @(Get-Data reviews | Where-Object { $_.settings.recurrence.pattern.type -and $_.status -ne "Completed" } | Where-Object { $text = ConvertTo-Json -InputObject @($_.scope, $_.instanceEnumerationScope) -Depth 10 -Compress; $text -match "inactiveDuration" -and $text -match "userType eq ('|\\u0027)Guest" })
    Test-Pass ($found.Count -gt 0) "$($found.Count) recurring access reviews of inactive guests."
}
