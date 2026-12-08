# XTAP-11: Partner B2B settings do not grant all users all apps without approval
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-11" @args; return }
$script:checks["XTAP-11"] = { Test-None (Get-Partner | Where-Object { $s = Get-Effective $_ "b2bCollaborationInbound"; $s.usersAndGroups.targets.target -contains "AllUsers" -and $s.applications.targets.target -contains "AllApplications" -and $s.usersAndGroups.accessType -eq "allowed" } | ForEach-Object { $_.tenantId }) "Review" }
