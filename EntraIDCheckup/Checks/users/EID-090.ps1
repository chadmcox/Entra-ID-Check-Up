# EID-090: Users that stopped synchronizing are reviewed
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-090" @args; return }
$script:checks["EID-090"] = { Test-None (Get-Data usersbasic | Where-Object { $_.onPremisesSyncEnabled -eq $false }) "Review" }
