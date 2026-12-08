# EID-048: Administrator accounts have no personal app consents
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-048" @args; return }
$script:checks["EID-048"] = { $admins = @(Get-RoleUser).id; Test-None (Get-SpName (Get-Grant -ConsentType "Principal" | Where-Object { $_.principalId -in $admins }).clientId) "Review" }
