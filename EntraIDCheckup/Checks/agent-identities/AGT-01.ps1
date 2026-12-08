# AGT-01: Users cannot create agent identity blueprints
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-01" @args; return }
$script:checks["AGT-01"] = { New-Result "Review" "Confirm default users cannot create blueprints (authorization policy)." }
