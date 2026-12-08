# GAP-30: Microsoft 365 group creation is restricted
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-30" @args; return }
$script:checks["GAP-30"] = { $v = Get-Setting "Group.Unified" "EnableGroupCreation"; Test-Pass ($v -eq "false") "EnableGroupCreation=$v (blank means allowed)." }
