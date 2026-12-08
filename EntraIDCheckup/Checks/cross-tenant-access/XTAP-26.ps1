# XTAP-26: Cross-cloud collaboration is enabled only where required
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-26" @args; return }
$script:checks["XTAP-26"] = { Test-None (Get-Data xtap | Select-Object -ExpandProperty allowedCloudEndpoints) "Review" }
