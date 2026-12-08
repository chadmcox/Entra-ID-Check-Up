# AGT-04: Blueprints, principals and agent identities have an active sponsor
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-04" @args; return }
$script:checks["AGT-04"] = { Test-None (Get-Blueprint | Where-Object { -not (Get-GraphItem "applications/$($_.id)/microsoft.graph.agentIdentityBlueprint/sponsors") }) }
