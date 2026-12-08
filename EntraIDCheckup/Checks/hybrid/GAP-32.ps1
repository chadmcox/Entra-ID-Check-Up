# GAP-32: Seamless single sign-on is disabled when not needed
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-32" @args; return }
$script:checks["GAP-32"] = { New-Result "Manual" "Confirm Seamless single sign-on state in Microsoft Entra Connect." }
