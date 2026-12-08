# EID-124: Admin consent request workflow is enabled
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-124" @args; return }
$script:checks["EID-124"] = { Test-Pass ([bool](Get-Data adminconsent).isEnabled) "adminConsentRequestPolicy.isEnabled=$((Get-Data adminconsent).isEnabled)" }
