# EID-063: Highly privileged roles have no standing assignments
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-063" @args; return }
$script:checks["EID-063"] = {
    $standing = @(Get-Data active | Where-Object { $_.assignmentType -eq "Assigned" -and -not $_.endDateTime -and $script:criticalRoles.Contains($_.roleDefinitionId) -and $_.principalId -notin $EmergencyAccountId })
    Test-None ($standing | ForEach-Object { "$($script:criticalRoles[$_.roleDefinitionId]): $($_.principal.displayName)" })
}
