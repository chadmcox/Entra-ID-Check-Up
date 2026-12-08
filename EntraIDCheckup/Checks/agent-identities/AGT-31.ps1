# AGT-31: Conditional Access blocks high-risk agents and risk is remediated
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-31" @args; return }
$script:checks["AGT-31"] = { Test-Policy { $_.conditions.agentIdRiskLevels -match "high" -and (Test-Grant $_ "block") } "No policy with agent risk high and block found. Verify in the portal." }
