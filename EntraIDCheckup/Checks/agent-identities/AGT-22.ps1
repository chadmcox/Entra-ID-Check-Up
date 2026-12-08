# AGT-22: Agent user accounts exist only where a user object is required
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-22" @args; return }
$script:checks["AGT-22"] = { Test-None (Get-Data agentusers) "Review" }
