# EID-189: Privileged users require compliant devices
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-189" @args; return }
$script:checks["EID-189"] = { Test-RoleCoverage { (Test-AllApps $_) -and (Test-Grant $_ "compliantDevice") -and (Test-NoLocationExclusion $_) } }
