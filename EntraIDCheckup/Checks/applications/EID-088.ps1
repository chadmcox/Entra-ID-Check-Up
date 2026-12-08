# EID-088: Applications use certificates or federation instead of secrets
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-088" @args; return }
$script:checks["EID-088"] = { Test-None (@(Get-Data apps) + @(Get-ThirdPartySp) | Where-Object { $_.passwordCredentials }) }
