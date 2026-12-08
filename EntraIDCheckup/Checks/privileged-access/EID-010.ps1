# EID-010: Guests hold no directory roles
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-010" @args; return }
$script:checks["EID-010"] = { $guests = @(Get-Data usersbasic | Where-Object { $_.userType -eq "Guest" }).id; Test-None (Get-RoleMember @((Get-Data assignments).roleDefinitionId + (Get-Data eligible).roleDefinitionId | Sort-Object -Unique) | Where-Object { $_.principalId -in $guests } | ForEach-Object { $_.principal }) }
