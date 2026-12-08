# AGT-24: Blueprint and agent redirect URIs are safe
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-24" @args; return }
$script:checks["AGT-24"] = { Test-None (Get-Blueprint | Where-Object { @($_.web.redirectUris) + @($_.spa.redirectUris) + @($_.publicClient.redirectUris) -match "\*|^http://" }) }
