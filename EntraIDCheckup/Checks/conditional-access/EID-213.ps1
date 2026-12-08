# EID-213: Exclusion groups stay small
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-213" @args; return }
$script:checks["EID-213"] = {
    $total = @(Get-Data usersbasic | Where-Object { $_.accountEnabled -and $_.userType -eq "Member" }).Count
    Test-None (Get-ExclusionGroup | Where-Object { @(Get-GraphItem "groups/$($_.id)/transitiveMembers/microsoft.graph.user?`$select=id").Count -gt ($total * 0.1) }) "Review"
}
