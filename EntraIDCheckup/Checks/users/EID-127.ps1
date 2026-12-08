# EID-127: Guests using personal email are reviewed
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-127" @args; return }
$script:checks["EID-127"] = { Test-None (Get-Data usersbasic | Where-Object { $_.userType -eq "Guest" -and $_.mail -match "@$script:personalMail" }) "Review" }
