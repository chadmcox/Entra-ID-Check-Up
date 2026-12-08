# EID-085: Group-based licensing has no errors
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-085" @args; return }
$script:checks["EID-085"] = { Test-None (Get-GraphItem "groups?`$filter=hasMembersWithLicenseErrors eq true&`$select=id,displayName") }
