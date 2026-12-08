# EID-009: MFA is required to register or join devices
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-009" @args; return }
$script:checks["EID-009"] = { Test-Policy { $_.conditions.applications.includeUserActions -contains "urn:user:registerdevice" -and (Test-Mfa $_) } }
