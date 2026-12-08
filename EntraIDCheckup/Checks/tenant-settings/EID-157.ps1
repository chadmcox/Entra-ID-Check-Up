# EID-157: Guest self-service sign-up is disabled
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-157" @args; return }
$script:checks["EID-157"] = { Test-Pass (-not (Get-Data selfsignup).selfServiceSignUp.isEnabled) "selfServiceSignUp=$((Get-Data selfsignup).selfServiceSignUp.isEnabled)" }
