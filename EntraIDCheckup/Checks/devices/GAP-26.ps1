# GAP-26: Device join is restricted and per-user device quota is limited
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-26" @args; return }
$script:checks["GAP-26"] = { $p = Get-Data devicepolicy; Test-Pass ($p.userDeviceQuota -le 20 -and $p.azureADJoin.allowedToJoin.'@odata.type' -notmatch "allDeviceRegistrationMembership") "quota=$($p.userDeviceQuota); join=$($p.azureADJoin.allowedToJoin.'@odata.type')" }
