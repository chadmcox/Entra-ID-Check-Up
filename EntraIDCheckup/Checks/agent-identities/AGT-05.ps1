# AGT-05: Blueprints and agent identities have an active technical owner
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-05" @args; return }
$script:checks["AGT-05"] = { Test-None (Get-Blueprint | Where-Object { -not (Get-Relation $_ "owners") }) }
