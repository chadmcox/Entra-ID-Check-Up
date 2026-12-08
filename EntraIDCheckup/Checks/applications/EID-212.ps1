# EID-212: Group membership management rights are limited
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-212" @args; return }
$script:checks["EID-212"] = { Test-None (Get-SpName (Get-GraphAppRole "^(Group|GroupMember)\.ReadWrite\.All$").principalId) "Review" }
