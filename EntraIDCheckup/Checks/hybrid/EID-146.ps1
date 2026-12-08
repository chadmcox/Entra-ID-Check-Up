# EID-146: Sync account source addresses are expected
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-146" @args; return }
$script:checks["EID-146"] = { if (-not (Test-Hybrid)) { return Skip-Cloud }; New-Result "Review" "Review sign-ins for: $(Format-Item @(Get-SyncUser))" }
