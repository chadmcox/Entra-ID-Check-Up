# EID-046: A custom banned password list is in use
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-046" @args; return }
$script:checks["EID-046"] = { $on = Get-Setting "Password Rule Settings" "EnableBannedPasswordCheck"; $list = Get-Setting "Password Rule Settings" "BannedPasswordList"; Test-Pass ($on -eq "True" -and $list) "enabled=$on; list present=$([bool]$list)" }
