# XTAP-29: Tenant restrictions v2 default policy blocks external accounts
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-29" @args; return }
$script:checks["XTAP-29"] = { $t = (Get-Xtap).tenantRestrictions; Test-Pass ($t.usersAndGroups.accessType -eq "blocked" -and $t.applications.accessType -eq "blocked") "users=$($t.usersAndGroups.accessType); apps=$($t.applications.accessType)" }
