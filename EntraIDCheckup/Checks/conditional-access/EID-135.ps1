# EID-135: Admin portals require phishing-resistant MFA
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-135" @args; return }
$script:checks["EID-135"] = { Test-Policy { (Test-AllUsers $_) -and (Test-Strong $_) -and ((Test-AllApps $_) -or $_.conditions.applications.includeApplications -contains "MicrosoftAdminPortals") -and $_.conditions.applications.excludeApplications -notcontains "MicrosoftAdminPortals" -and (Test-NoRisk $_) } }
