# EID-197: Exclusion groups have recurring access reviews
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-197" @args; return }
$script:checks["EID-197"] = {
    $groups = @(Get-ExclusionGroup); $reviews = ConvertTo-Json -InputObject @(Get-Data reviews) -Depth 12
    Test-None ($groups | Where-Object { $reviews -notmatch $_.id })
}
