# GAP-03: Phishing-resistant MFA is enforced for all users
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-03" @args; return }
$script:checks["GAP-03"] = { Test-Policy { (Test-AllUsers $_) -and (Test-AllApps $_) -and (Test-Strong $_) } }
