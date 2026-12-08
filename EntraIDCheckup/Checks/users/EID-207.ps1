# EID-207: Shared mailbox accounts cannot sign in
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-207" @args; return }
$script:checks["EID-207"] = { New-Result "Review" "$(@(Get-MemberUser | Where-Object { $_.accountEnabled -and $_.mail -and -not $_.assignedLicenses }).Count) enabled, unlicensed accounts with mail. Compare with the shared mailbox list in Exchange." }
