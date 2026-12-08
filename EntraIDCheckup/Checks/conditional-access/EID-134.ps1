# EID-134: Guests are blocked from admin portals
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-134" @args; return }
$script:checks["EID-134"] = { Test-Policy { (Test-Guest $_) -and (Test-Grant $_ "block") -and $_.conditions.applications.includeApplications -contains "MicrosoftAdminPortals" } }
