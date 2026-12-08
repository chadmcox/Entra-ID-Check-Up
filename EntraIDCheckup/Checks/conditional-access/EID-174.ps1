# EID-174: Trusted network exclusions are limited
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-174" @args; return }
$script:checks["EID-174"] = { Test-None (Get-Policy | Where-Object { (Test-Mfa $_) -and @($_.conditions.locations.excludeLocations).Count -gt 2 }) "Review" }
