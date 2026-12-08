# EID-147: Unused sync accounts are removed
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-147" @args; return }
$script:checks["EID-147"] = { if (-not (Test-Hybrid)) { return Skip-Cloud }; $ids = @(Get-SyncUser).id; Test-None (Get-Data users | Where-Object { $_.id -in $ids -and (Test-Old $_.signInActivity.lastSignInDateTime 30) -and (Test-Old $_.signInActivity.lastNonInteractiveSignInDateTime 30) }) }
