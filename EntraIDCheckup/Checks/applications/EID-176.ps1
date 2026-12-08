# EID-176: Redirect URIs use HTTPS
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-176" @args; return }
$script:checks["EID-176"] = { Test-None (@(Get-Data apps) | Where-Object { @($_.web.redirectUris) + @($_.spa.redirectUris) + @($_.publicClient.redirectUris) -match "^http://(?!localhost|127\.0\.0\.1)" }) }
