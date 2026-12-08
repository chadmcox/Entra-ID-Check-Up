# AGT-10: Blueprints do not use client secrets
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-10" @args; return }
$script:checks["AGT-10"] = { Test-None (Get-Blueprint | Where-Object { $_.passwordCredentials }) }
