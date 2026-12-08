# EID-129: Disabled hybrid devices are not still signing in
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-129" @args; return }
$script:checks["EID-129"] = { Test-None (Get-SignIn "status/errorCode eq 135011" | ForEach-Object { $_.deviceDetail.displayName } | Sort-Object -Unique) }
