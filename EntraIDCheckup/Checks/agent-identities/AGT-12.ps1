# AGT-12: Blueprint federated credential trust is narrow and approved
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-12" @args; return }
$script:checks["AGT-12"] = { Test-None (Get-Blueprint | ForEach-Object { $b = $_; Get-GraphItem "applications/$($b.id)/federatedIdentityCredentials" | ForEach-Object { "$($b.displayName): $($_.issuer) $($_.subject)" } }) "Review" }
