# GAP-29: Non-administrators cannot create tenants
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-29" @args; return }
$script:checks["GAP-29"] = { $v = (Get-DefaultPermission).allowedToCreateTenants; Test-Pass (-not $v) "allowedToCreateTenants=$v" }
