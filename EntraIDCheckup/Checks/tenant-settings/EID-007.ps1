# EID-007: Only administrators can register applications
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-007" @args; return }
$script:checks["EID-007"] = { Test-Pass (-not (Get-DefaultPermission).allowedToCreateApps) "allowedToCreateApps=$((Get-DefaultPermission).allowedToCreateApps)" }
