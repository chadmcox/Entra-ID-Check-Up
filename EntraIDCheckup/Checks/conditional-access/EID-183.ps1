# EID-183: Risky sign-ins cannot register security information
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-183" @args; return }
$script:checks["EID-183"] = { Test-Policy { (Test-AllUsers $_) -and (Test-Grant $_ "block") -and $_.conditions.applications.includeUserActions -contains "urn:user:registersecurityinfo" -and $_.conditions.signInRiskLevels -contains "high" } }
