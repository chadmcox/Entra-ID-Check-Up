# EID-182: Risky sign-ins are blocked from admin portals
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-182" @args; return }
$script:checks["EID-182"] = { Test-Policy { (Test-AllUsers $_) -and (Test-Grant $_ "block") -and $_.conditions.applications.includeApplications -match "^(All|MicrosoftAdminPortals)$" -and $_.conditions.signInRiskLevels -contains "high" -and $_.conditions.signInRiskLevels -contains "medium" } }
