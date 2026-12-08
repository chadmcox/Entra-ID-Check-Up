# EID-091: Users are registered for password reset
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-091" @args; return }
$script:checks["EID-091"] = { Test-None (Get-Data registration | Where-Object { $_.isSsprEnabled -and -not $_.isSsprRegistered }) }
