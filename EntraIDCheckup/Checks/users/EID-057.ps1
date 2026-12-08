# EID-057: Enabled users have a usage location
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-057" @args; return }
$script:checks["EID-057"] = { Test-None (Get-MemberUser | Where-Object { $_.accountEnabled -and -not $_.usageLocation }) }
