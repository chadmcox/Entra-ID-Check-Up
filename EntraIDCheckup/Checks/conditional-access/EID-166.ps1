# EID-166: Conditional Access references only existing objects
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-166" @args; return }
$script:checks["EID-166"] = {
    $known = @("All", "None", "GuestsOrExternalUsers", "AllTrusted") + @(Get-Data usersbasic).id + @(Get-Data groups).id + @(Get-Data locations).id
    $refs = Get-Data ca | ForEach-Object { $_.conditions.users.includeUsers; $_.conditions.users.excludeUsers; $_.conditions.users.includeGroups; $_.conditions.users.excludeGroups; $_.conditions.locations.includeLocations; $_.conditions.locations.excludeLocations }
    Test-None (@($refs) | Where-Object { $_ -match "^[0-9a-f-]{36}$" -and $_ -notin $known -and $_ -ne "00000000-0000-0000-0000-000000000000" } | Sort-Object -Unique)
}
