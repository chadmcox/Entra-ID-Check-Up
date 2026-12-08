# EID-155: Guest directory access is restricted
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-155" @args; return }
$script:checks["EID-155"] = { $role = (Get-Data authz).guestUserRoleId; Test-Pass ($role -eq "2af84b1e-32c8-42b7-82bc-daa82404023b") "guestUserRoleId=$role" }
