# AGT-20: Agent identities are not in groups that grant sensitive access without approval
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-20" @args; return }
$script:checks["AGT-20"] = { Test-None (Get-Data agents | Where-Object { Get-GraphItem "servicePrincipals/$($_.id)/transitiveMemberOf/microsoft.graph.group?`$select=id" }) "Review" }
