# XTAP-28: Invitation redemption identity provider order is intentional
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-28" @args; return }
$script:checks["XTAP-28"] = { New-Result "Review" ((Get-Xtap).invitationRedemptionIdentityProviderConfiguration | ConvertTo-Json -Compress -Depth 5) }
