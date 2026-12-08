# EID-118: Emergency access accounts are excluded from restrictive policies
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-118" @args; return }
$script:checks["EID-118"] = {
    if (-not $EmergencyAccountId.Count) { return New-Result "Skipped" "Provide -EmergencyAccountId." }
    Test-None (Get-Policy | Where-Object { $p = $_; ((Test-AllUsers $p) -or (Test-Grant $p "block")) -and ($EmergencyAccountId | Where-Object { $p.conditions.users.excludeUsers -notcontains $_ }) }) "Review"
}
