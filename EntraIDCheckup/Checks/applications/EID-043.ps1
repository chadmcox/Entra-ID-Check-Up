# EID-043: High-risk delegated permissions are justified
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-043" @args; return }
$script:checks["EID-043"] = { Test-None (Get-SpName (Get-Grant -Scope "AppRoleAssignment\.ReadWrite\.All|RoleManagement\.ReadWrite|Directory\.ReadWrite\.All|Directory\.AccessAsUser\.All|Application\.ReadWrite\.All|Mail\.(Read|Send)").clientId) "Review" }
