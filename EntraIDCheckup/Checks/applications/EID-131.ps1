# EID-131: Application credential lifetimes are limited
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-131" @args; return }
$script:checks["EID-131"] = { Test-None (@(Get-Data apps) + @(Get-ThirdPartySp) | Where-Object { Get-AppCredential $_ | Where-Object { ([datetime]$_.endDateTime - [datetime]$_.startDateTime).TotalDays -gt 366 } }) }
