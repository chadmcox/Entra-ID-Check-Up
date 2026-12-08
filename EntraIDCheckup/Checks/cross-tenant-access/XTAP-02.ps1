# XTAP-02: Default B2B collaboration inbound matches risk appetite
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-02" @args; return }
$script:checks["XTAP-02"] = { $s = (Get-Xtap).b2bCollaborationInbound; New-Result $(if (Test-Blocked $s) { "Pass" } else { "Review" }) "users=$($s.usersAndGroups.accessType); apps=$($s.applications.accessType)" }
