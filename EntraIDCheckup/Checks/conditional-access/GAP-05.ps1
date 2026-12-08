# GAP-05: Managed device is required to register security information
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-05" @args; return }
$script:checks["GAP-05"] = { Test-Policy { $_.conditions.applications.includeUserActions -contains "urn:user:registersecurityinfo" -and ((Test-Grant $_ "compliantDevice") -or (Test-Grant $_ "domainJoinedDevice")) } }
