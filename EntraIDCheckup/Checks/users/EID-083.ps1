# EID-083: Emergency access accounts are tested and monitored
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-083" @args; return }
$script:checks["EID-083"] = {
    if (-not $EmergencyAccountId.Count) { return New-Result "Skipped" "Provide -EmergencyAccountId." }
    New-Result "Review" "Confirm drill and alert records. Last sign-ins: $((Get-Data users | Where-Object { $_.id -in $EmergencyAccountId } | ForEach-Object { "$($_.userPrincipalName)=$($_.signInActivity.lastSignInDateTime)" }) -join '; ')"
}
