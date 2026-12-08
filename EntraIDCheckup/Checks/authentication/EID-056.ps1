# EID-056: Guest one-time passcode setting matches policy
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-056" @args; return }
$script:checks["EID-056"] = { New-Result "Review" "Email one-time passcode for external users: $((Get-Method 'email').allowExternalIdToUseEmailOtp)" }
