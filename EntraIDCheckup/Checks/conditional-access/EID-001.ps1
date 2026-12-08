# EID-001: Privileged roles require phishing-resistant MFA
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-001" @args; return }
$script:checks["EID-001"] = { Test-RoleCoverage { (Test-AllApps $_) -and (Test-Strong $_) -and (Test-NoRisk $_) -and (Test-NoLocationExclusion $_) } }
