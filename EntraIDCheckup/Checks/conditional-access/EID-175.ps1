# EID-175: Access requires a compliant or trusted device
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-175" @args; return }
$script:checks["EID-175"] = { Test-Policy { (Test-AllUsers $_) -and ($_.conditions.applications.includeApplications -match "^(All|Office365)$") -and ((Test-Grant $_ "compliantDevice") -or (Test-Grant $_ "domainJoinedDevice")) } }
