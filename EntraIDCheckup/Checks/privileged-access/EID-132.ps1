# EID-132: Privileged accounts are separate and cloud-only
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-132" @args; return }
$script:checks["EID-132"] = { Test-None (Get-RoleUser | Where-Object { $_.onPremisesSyncEnabled }) }
