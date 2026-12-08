# EID-173: Personal alternate email addresses are removed
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-173" @args; return }
$script:checks["EID-173"] = { Test-None (Get-MemberUser | Where-Object { $_.otherMails -match "@$script:personalMail" }) "Review" }
