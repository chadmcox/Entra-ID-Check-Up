# EID-194: Applications require user assignment
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-194" @args; return }
$script:checks["EID-194"] = { Test-None (Get-ThirdPartySp | Where-Object { $_.accountEnabled -and -not $_.appRoleAssignmentRequired -and $_.tags -contains "WindowsAzureActiveDirectoryIntegratedApp" }) "Review" }
