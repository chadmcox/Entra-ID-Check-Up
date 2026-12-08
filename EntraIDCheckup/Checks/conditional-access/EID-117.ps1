# EID-117: Conditional Access exclusions use groups
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-117" @args; return }
$script:checks["EID-117"] = { Test-None (Get-Policy | Where-Object { @($_.conditions.users.excludeUsers).Count -gt 2 -and -not $_.conditions.users.excludeGroups }) "Review" }
