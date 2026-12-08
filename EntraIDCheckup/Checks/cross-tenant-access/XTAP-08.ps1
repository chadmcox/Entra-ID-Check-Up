# XTAP-08: Every partner entry has an owner, purpose and review date
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-08" @args; return }
$script:checks["XTAP-08"] = { Test-Unapproved (Get-Partner).tenantId }
