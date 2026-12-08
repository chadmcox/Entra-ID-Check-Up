# EID-041: Apps consented by a single user are reviewed
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-041" @args; return }
$script:checks["EID-041"] = { Test-None (Get-SpName @((Get-Grant -ConsentType "Principal").clientId | Sort-Object -Unique)) "Review" }
