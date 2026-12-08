# EID-037: Personal Microsoft accounts that mimic work accounts are removed
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-037" @args; return }
$script:checks["EID-037"] = { Test-None (Get-Data usersbasic | Where-Object { $_.identities.issuer -contains "MicrosoftAccount" -and (@(Get-Data domains).id -contains ($_.mail -split "@")[-1]) }) }
