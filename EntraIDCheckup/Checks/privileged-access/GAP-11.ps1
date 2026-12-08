# GAP-11: Emergency access has two cloud-only accounts and a drill at least every 90 days
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-11" @args; return }
$script:checks["GAP-11"] = {
    if ($EmergencyAccountId.Count -lt 2) { return New-Result "Skipped" "Provide two IDs with -EmergencyAccountId." }
    $good = @(Get-RoleUser $script:globalAdmin | Where-Object { $_.id -in $EmergencyAccountId -and -not $_.onPremisesSyncEnabled })
    New-Result $(if ($good.Count -ge 2) { "Review" } else { "Fail" }) "$($good.Count) cloud-only emergency Global Administrators. Confirm drill dates."
}
