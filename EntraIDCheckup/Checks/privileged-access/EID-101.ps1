# EID-101: Global Administrators are not Domain Services administrators
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-101" @args; return }
$script:checks["EID-101"] = { $g = Get-Data groups | Where-Object { $_.displayName -eq "AAD DC Administrators" }; if (-not $g) { return New-Result "Skipped" "No Domain Services administrator group." }; $ga = @(Get-RoleUser $script:globalAdmin).id; Test-None (Get-GraphItem "groups/$($g.id)/members?`$select=id,userPrincipalName" | Where-Object { $_.id -in $ga }) }
