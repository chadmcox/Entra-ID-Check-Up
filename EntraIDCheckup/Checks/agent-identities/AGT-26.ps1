# AGT-26: Blueprints and agents have clear names, descriptions and a service record
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-26" @args; return }
$script:checks["AGT-26"] = { Test-None (Get-Blueprint | Where-Object { -not $_.description -or -not $_.serviceManagementReference }) }
