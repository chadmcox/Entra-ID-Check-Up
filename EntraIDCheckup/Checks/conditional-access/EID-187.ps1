# EID-187: All users require MFA on all resources
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-187" @args; return }
$script:checks["EID-187"] = { Test-Policy { (Test-AllUsers $_) -and (Test-AllApps $_) -and (Test-Mfa $_) -and (Test-NoRisk $_) -and $_.grantControls.builtInControls -notcontains "compliantDevice" } }
