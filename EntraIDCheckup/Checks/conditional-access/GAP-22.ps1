# GAP-22: Token protection is enforced where supported
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-22" @args; return }
$script:checks["GAP-22"] = { Test-Policy { $_.sessionControls.secureSignInSession.isEnabled } }
