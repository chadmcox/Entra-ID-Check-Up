# AGT-30: Conditional Access covers agent identities and agent users
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-30" @args; return }
$script:checks["AGT-30"] = { New-Result "Review" "$(@(Get-Policy | Where-Object { $_.conditions.clientApplications.includeAgentIdServicePrincipals }).Count) enabled policies target agent identities. Confirm agent users are covered." }
