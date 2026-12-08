# EID-008: Only approved users can create security groups
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-008" @args; return }
$script:checks["EID-008"] = { Test-Pass (-not (Get-DefaultPermission).allowedToCreateSecurityGroups) "allowedToCreateSecurityGroups=$((Get-DefaultPermission).allowedToCreateSecurityGroups)" }
