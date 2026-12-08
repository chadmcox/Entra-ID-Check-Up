# EID-079: Administrator accounts have no mailbox
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-079" @args; return }
$script:checks["EID-079"] = { Test-None (Get-RoleUser | Where-Object { $_.mail -and $_.assignedLicenses }) "Review" }
