# AGT-19: Agent identities and agent users hold no privileged directory roles
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-19" @args; return }
$script:checks["AGT-19"] = { $ids = Get-AgentIdList; Test-None (@(Get-Data assignments) + @(Get-Data eligible) | Where-Object { $_.principalId -in $ids } | ForEach-Object { $_.principal }) }
