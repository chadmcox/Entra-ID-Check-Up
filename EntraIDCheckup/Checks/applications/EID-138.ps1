# EID-138: Delegated file and site permissions are reviewed
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-138" @args; return }
$script:checks["EID-138"] = { Test-None (Get-SpName (Get-Grant -Scope "(Sites|Files)\.(FullControl|Manage|Read|ReadWrite)(\.All)?").clientId) "Review" }
