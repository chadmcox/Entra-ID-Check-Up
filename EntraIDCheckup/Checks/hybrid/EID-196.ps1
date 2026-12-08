# EID-196: Sync accounts cannot receive Temporary Access Pass
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-196" @args; return }
$script:checks["EID-196"] = { if ((Get-Method "TemporaryAccessPass").state -ne "enabled") { return New-Result "Pass" "Temporary Access Pass is disabled." }; if (-not (Test-Hybrid)) { return Skip-Cloud }; New-Result "Review" "Confirm these are excluded from Temporary Access Pass: $(Format-Item @(Get-SyncUser))" }
