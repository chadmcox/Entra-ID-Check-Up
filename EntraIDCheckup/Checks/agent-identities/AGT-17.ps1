# AGT-17: Effective agent permissions, direct plus inherited, have no high-risk Graph access
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-17" @args; return }
$script:checks["AGT-17"] = { $ids = Get-AgentIdList; Test-None (Get-SpName (Get-GraphAppRole "ReadWrite\.All$|^Mail\.|^RoleManagement\.|FullControl").principalId | Where-Object { $_.id -in $ids }) }
