# AGT-15: Enumerated inheritable permissions contain no unapproved high-impact scopes
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-15" @args; return }
$script:checks["AGT-15"] = { Test-None (Get-Blueprint | Where-Object { Get-Relation $_ "inheritablePermissions" }) "Review" }
