# EID-199: Guest access has recurring reviews
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-199" @args; return }
$script:checks["EID-199"] = { Test-Pass ([string](ConvertTo-Json -InputObject @(Get-Data reviews) -Depth 12) -match "userType eq ('|\\u0027)Guest") "Looks for an access review scoped to guests." }
