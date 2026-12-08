# EID-200: Report suspicious activity is enabled
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-200" @args; return }
$script:checks["EID-200"] = { $s = (Get-Data methods).reportSuspiciousActivitySettings; Test-Pass ($s.state -eq "enabled" -and $s.includeTarget.id -eq "all_users") "state=$($s.state); target=$($s.includeTarget.id)" }
