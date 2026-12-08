# EID-103: License readiness: Conditional Access
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-103" @args; return }
$script:checks["EID-103"] = { New-Result "Review" "Entra ID P1: $(Test-License 'AAD_PREMIUM'); P2: $(Test-License 'AAD_PREMIUM_P2'); Governance: $(Test-License 'Entra_Identity_Governance'). Compare with the features you use." }
