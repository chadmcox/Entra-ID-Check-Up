# EID-044: Password protection is enforced for on-premises AD
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-044" @args; return }
$script:checks["EID-044"] = { $on = Get-Setting "Password Rule Settings" "EnableBannedPasswordCheckOnPremises"; $mode = Get-Setting "Password Rule Settings" "BannedPasswordCheckOnPremisesMode"; Test-Pass ($on -eq "True" -and $mode -match "^Enforce") "enabled=$on; mode=$mode" }
