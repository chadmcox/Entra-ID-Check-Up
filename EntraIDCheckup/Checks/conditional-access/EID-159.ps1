# EID-159: Guests require MFA
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-159" @args; return }
$script:checks["EID-159"] = { Test-Policy { (Test-Guest $_) -and (Test-AllApps $_) -and (Test-Mfa $_) -and (Test-NoRisk $_) } }
