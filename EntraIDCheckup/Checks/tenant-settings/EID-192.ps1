<#PSScriptInfo
.VERSION 2026.12
.GUID d8719832-8e4c-4f9a-bc5a-5e5d1c4a1400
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
Track your Identity Secure Score.
url: https://learn.microsoft.com/entra/identity/monitoring-health/concept-identity-secure-score
#>
<#
.SYNOPSIS
Track your Identity Secure Score (EID-192)
.DESCRIPTION
The score is a running list of improvements. This lists identity actions that are below full score.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: SecurityEvents.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-192.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-192" @args; return }
$script:checks["EID-192"] = {
    $score = (Invoke-GraphPage 'security/secureScores?$top=1').value | Select-Object -First 1
    $max = @{}; Get-GraphItem "security/secureScoreControlProfiles" | ForEach-Object { $max[$_.id] = $_.maxScore }
    $open = @($score.controlScores | Where-Object { $_.controlCategory -eq "Identity" -and $max[$_.controlName] -and [double]$_.score -lt [double]$max[$_.controlName] } | ForEach-Object { "$($_.controlName) $($_.score)/$($max[$_.controlName])" })
    New-Result "Review" "Secure Score $($score.currentScore) of $($score.maxScore). Identity actions below full score $(Format-Item $open)"
}
