# EID-214: Risky agent identities and agent users are blocked
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-214" @args; return }
$script:checks["EID-214"] = { Test-Policy { $_.conditions.agentIdRiskLevels -match "high" -and (Test-Grant $_ "block") } "No policy with agent risk high and block found. Verify in the portal." }
