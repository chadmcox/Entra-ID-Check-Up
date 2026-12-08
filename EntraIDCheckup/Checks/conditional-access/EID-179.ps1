# EID-179: Risky workload identities are blocked
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-179" @args; return }
$script:checks["EID-179"] = { Test-Policy { (Test-Grant $_ "block") -and $_.conditions.clientApplications.includeServicePrincipals -and $_.conditions.servicePrincipalRiskLevels -contains "high" } }
