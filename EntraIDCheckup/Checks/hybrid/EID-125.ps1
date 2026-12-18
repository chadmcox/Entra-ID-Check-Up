<#PSScriptInfo
.VERSION 2026.12
.GUID b46def5c-d78b-403f-a5df-2fa839deffcf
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
Set the accidental delete threshold deliberately.
url: https://learn.microsoft.com/entra/identity/hybrid/connect/how-to-connect-sync-feature-prevent-accidental-deletes
#>
<#
.SYNOPSIS
Set the accidental delete threshold deliberately (EID-125)
.DESCRIPTION
The threshold stops a sync mistake from deleting many objects. This fails when the feature is off and passes when a count or percentage threshold is set. Confirm the threshold suits your directory size.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: OnPremDirectorySynchronization.Read.All Organization.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-125.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-125" @args; return }
$script:checks["EID-125"] = {
    if (-not (Test-Hybrid)) { return Skip-Cloud }
    $a = (Get-Data onpremsync).configuration.accidentalDeletionPrevention
    if (-not $a.synchronizationPreventionType) { return New-Result "Review" "Accidental deletion settings not returned. Check on the sync server." }
    if ($a.synchronizationPreventionType -eq "disabled") { return New-Result "Fail" "Accidental deletion prevention is off." }
    Test-Pass ($a.synchronizationPreventionType -in "enabledForCount", "enabledForPercentage") "type=$($a.synchronizationPreventionType); threshold=$($a.alertThreshold). Confirm the threshold suits your directory size."
}
