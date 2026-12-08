# GAP-07: System-preferred MFA is enabled
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-07" @args; return }
$script:checks["GAP-07"] = { $s = (Get-Data methods).systemCredentialPreferences.state; Test-Pass ($s -ne "disabled") "systemCredentialPreferences=$s" }
