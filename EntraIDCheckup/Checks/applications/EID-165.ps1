# EID-165: Key credentials exposed by CVE-2021-42306 are remediated
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-165" @args; return }
$script:checks["EID-165"] = { New-Result "Manual" "Run Microsoft's CVE-2021-42306 remediation guidance; Graph does not return key values." }
