# GAP-16: App management policy blocks secrets and limits credential lifetime
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-16" @args; return }
$script:checks["GAP-16"] = { $p = Get-Data appmgmt; New-Result $(if ($p.isEnabled) { "Review" } else { "Fail" }) "defaultAppManagementPolicy.isEnabled=$($p.isEnabled). Confirm secret block and lifetime limits." }
