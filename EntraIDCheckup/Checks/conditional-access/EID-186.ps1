# EID-186: Workload identities are restricted to trusted networks
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-186" @args; return }
$script:checks["EID-186"] = { Test-Policy { (Test-Grant $_ "block") -and $_.conditions.clientApplications.includeServicePrincipals -and $_.conditions.locations.includeLocations -contains "All" -and $_.conditions.locations.excludeLocations } }
