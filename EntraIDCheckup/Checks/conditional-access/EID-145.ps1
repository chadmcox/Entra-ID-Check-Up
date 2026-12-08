# EID-145: Sync accounts are restricted to trusted locations
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-145" @args; return }
$script:checks["EID-145"] = { Test-Policy { $_.conditions.users.includeRoles -contains "d29b2b05-8046-44ba-8758-1e26182fcf32" -and (Test-Grant $_ "block") -and $_.conditions.locations.excludeLocations } }
