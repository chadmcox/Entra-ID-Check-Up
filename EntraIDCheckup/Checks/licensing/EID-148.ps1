# EID-148: Security defaults are on when Conditional Access is unavailable
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-148" @args; return }
$script:checks["EID-148"] = { if (Test-License "AAD_PREMIUM") { New-Result "Skipped" "Premium licensing present; use Conditional Access." } else { Test-Pass ([bool](Get-Data secdefaults).isEnabled) "securityDefaults=$((Get-Data secdefaults).isEnabled)" } }
