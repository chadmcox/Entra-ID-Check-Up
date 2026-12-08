# EID-023: Application credentials are not expired or expiring
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-023" @args; return }
$script:checks["EID-023"] = { Test-None (@(Get-Data apps) + @(Get-ThirdPartySp) | Where-Object { Get-AppCredential $_ | Where-Object { $_.usage -ne "Verify" -and [datetime]$_.endDateTime -lt (Get-Date).AddDays(30) } }) }
