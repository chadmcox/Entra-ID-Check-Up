# EID-082: Emergency access accounts use phishing-resistant MFA
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-082" @args; return }
$script:checks["EID-082"] = {
    if (-not $EmergencyAccountId.Count) { return New-Result "Skipped" "Provide -EmergencyAccountId." }
    Test-None (Get-Registration $EmergencyAccountId | Where-Object { -not ($_.methodsRegistered -match "fido2|passKey|x509") })
}
