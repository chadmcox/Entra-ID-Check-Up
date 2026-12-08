# AGT-14: Blueprint inheritable permissions are enumerated, never all-allowed
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-14" @args; return }
$script:checks["AGT-14"] = { Test-None (Get-Blueprint | Where-Object { (Get-Relation $_ "inheritablePermissions" | ConvertTo-Json -Depth 8) -match "allAllowed" }) }
