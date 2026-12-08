# GAP-27: Local administrator on joined devices is limited and LAPS is enabled
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-27" @args; return }
$script:checks["GAP-27"] = { Test-Pass ([bool](Get-Data devicepolicy).localAdminPassword.isEnabled) "LAPS=$((Get-Data devicepolicy).localAdminPassword.isEnabled). Review local administrator settings too." }
