# EID-072: Unused applications are disabled
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-072" @args; return }
$script:checks["EID-072"] = { $activity = @(Get-GraphItem "reports/servicePrincipalSignInActivities"); $recent = @($activity | Where-Object { -not (Test-Old $_.lastSignInActivity.lastSignInDateTime $StaleDays) }).appId; Test-None (Get-ThirdPartySp | Where-Object { $_.accountEnabled -and $_.appId -notin $recent }) "Review" }
