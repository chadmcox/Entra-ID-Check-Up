# EID-073: Cloud passwords do not expire
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-073" @args; return }
$script:checks["EID-073"] = { Test-None (Get-Data domains | Where-Object { $_.authenticationType -eq "Managed" -and $_.isVerified -and $_.passwordValidityPeriodInDays -and $_.passwordValidityPeriodInDays -ne 2147483647 }) }
