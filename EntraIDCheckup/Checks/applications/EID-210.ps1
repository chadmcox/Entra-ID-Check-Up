# EID-210: Credential-adding rights on applications are limited
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-210" @args; return }
$script:checks["EID-210"] = { Test-None (Get-SpName (Get-GraphAppRole "^Application\.ReadWrite\.All$").principalId) "Review" }
