# EID-100: Domain Services administrators are limited
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-100" @args; return }
$script:checks["EID-100"] = { $g = Get-Data groups | Where-Object { $_.displayName -eq "AAD DC Administrators" }; if (-not $g) { return New-Result "Skipped" "No Domain Services administrator group." }; $m = @(Get-GraphItem "groups/$($g.id)/members?`$select=id,userPrincipalName"); Test-Pass ($m.Count -le 5) "$($m.Count) members." }
