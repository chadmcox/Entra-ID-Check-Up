# XTAP-15: Trusted or not, external users are required to do MFA by Conditional Access
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-15" @args; return }
$script:checks["XTAP-15"] = { Test-Policy { (Test-Guest $_) -and (Test-AllApps $_) -and (Test-Mfa $_) -and (Test-NoRisk $_) } }
