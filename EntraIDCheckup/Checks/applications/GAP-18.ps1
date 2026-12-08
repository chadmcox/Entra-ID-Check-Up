# GAP-18: Federated credential subjects are specific and immutable
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-18" @args; return }
$script:checks["GAP-18"] = { Test-None (Get-Data appfic | Where-Object { $_.federatedIdentityCredentials.subject -match "\*|pull_request" }) "Review" }
