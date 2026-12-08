# EID-030: Microsoft 365 groups have an expiration policy
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-030" @args; return }
$script:checks["EID-030"] = { $p = Get-Data lifecycle | Select-Object -First 1; Test-Pass ($p.managedGroupTypes -eq "All" -and $p.alternateNotificationEmails) "managedGroupTypes=$($p.managedGroupTypes)" }
