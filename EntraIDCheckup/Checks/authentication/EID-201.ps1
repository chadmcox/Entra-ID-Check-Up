# EID-201: Authentication methods migration is complete
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-201" @args; return }
$script:checks["EID-201"] = { $s = (Get-Data methods).policyMigrationState; Test-Pass ($s -eq "migrationComplete" -or -not $s) "policyMigrationState=$s" }
