# GAP-06: Smart lockout threshold and duration meet the chosen profile
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-06" @args; return }
$script:checks["GAP-06"] = { $t = Get-Setting "Password Rule Settings" "LockoutThreshold"; $d = Get-Setting "Password Rule Settings" "LockoutDurationInSeconds"; Test-Pass ((-not $t -or [int]$t -le 10) -and (-not $d -or [int]$d -ge 60)) "threshold=$t; duration=$d (blank means default)." }
