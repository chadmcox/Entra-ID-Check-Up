# EID-144: Sync accounts access only expected resources
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-144" @args; return }
$script:checks["EID-144"] = { if (-not (Test-Hybrid)) { return Skip-Cloud }; New-Result "Review" "Review sign-ins for: $(Format-Item @(Get-SyncUser))" }
