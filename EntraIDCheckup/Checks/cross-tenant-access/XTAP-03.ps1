# XTAP-03: Default B2B collaboration outbound is restricted for sensitive tenants
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-03" @args; return }
$script:checks["XTAP-03"] = { $s = (Get-Xtap).b2bCollaborationOutbound; New-Result $(if (Test-Blocked $s) { "Pass" } else { "Review" }) "users=$($s.usersAndGroups.accessType); apps=$($s.applications.accessType)" }
