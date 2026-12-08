# AGT-11: Blueprint credentials are unexpired, short-lived and few
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-11" @args; return }
$script:checks["AGT-11"] = { Test-None (Get-Blueprint | Where-Object { @($_.passwordCredentials) + @($_.keyCredentials) | Where-Object { $_ -and ([datetime]$_.endDateTime -lt (Get-Date).AddDays(30) -or ([datetime]$_.endDateTime - [datetime]$_.startDateTime).TotalDays -gt 366) } }) }
