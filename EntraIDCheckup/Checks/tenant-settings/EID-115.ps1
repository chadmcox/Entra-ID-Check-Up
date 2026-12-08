# EID-115: External identity providers are approved
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-115" @args; return }
$script:checks["EID-115"] = { Test-None (Get-GraphItem "identity/identityProviders") "Review" }
