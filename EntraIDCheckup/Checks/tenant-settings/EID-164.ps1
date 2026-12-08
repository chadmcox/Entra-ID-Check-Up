# EID-164: Risk-based step-up consent is enabled
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-164" @args; return }
$script:checks["EID-164"] = { $v = Get-Setting "Consent Policy Settings" "BlockUserConsentForRiskyApps"; Test-Pass ($v -ne "False") "BlockUserConsentForRiskyApps=$v (blank means default)." }
