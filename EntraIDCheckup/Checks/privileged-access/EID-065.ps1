# EID-065: Role activation requires MFA or authentication context
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-065" @args; return }
$script:checks["EID-065"] = { Test-None (Get-PimRule "Enablement_EndUser_Assignment" | Where-Object { $_.rule.enabledRules -notcontains "MultiFactorAuthentication" -and -not (Get-Data pim | Where-Object { $_.policy.rules | Where-Object { $_.id -eq "AuthenticationContext_EndUser_Assignment" -and $_.isEnabled } }) }) }
