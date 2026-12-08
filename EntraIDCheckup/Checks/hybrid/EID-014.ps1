# EID-014: Password hash synchronization is healthy
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-014" @args; return }
$script:checks["EID-014"] = { if (-not (Test-Hybrid)) { return Skip-Cloud }; $t = (Get-Data org).onPremisesLastPasswordSyncDateTime; Test-Pass (-not (Test-Old $t 1)) "lastPasswordSync=$t" }
