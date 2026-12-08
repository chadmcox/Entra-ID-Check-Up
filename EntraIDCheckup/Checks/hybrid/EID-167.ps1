# EID-167: Sync account passwords are rotated
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-167" @args; return }
$script:checks["EID-167"] = { if (-not (Test-Hybrid)) { return Skip-Cloud }; Test-None (Get-SyncUser | Where-Object { Test-Old $_.lastPasswordChangeDateTime 365 }) }
