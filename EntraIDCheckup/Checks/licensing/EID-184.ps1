# EID-184: Privileged users have Identity Protection and PIM licensing
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-184" @args; return }
$script:checks["EID-184"] = { New-Result "Review" "$(@(Get-RoleUser).Count) privileged users. P2 present: $(Test-License 'AAD_PREMIUM_P2'). Confirm each is licensed." }
