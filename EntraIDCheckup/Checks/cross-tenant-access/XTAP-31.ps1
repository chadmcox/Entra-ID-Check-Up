# XTAP-31: Consumer Microsoft accounts are controlled by tenant restrictions
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-31" @args; return }
$script:checks["XTAP-31"] = { Test-Pass ([bool](Get-Partner | Where-Object { $_.tenantId -eq "9188040d-6c67-4c5b-b112-36a304b66dad" -and $_.tenantRestrictions })) "Looks for a tenant restrictions policy on the Microsoft accounts organization." }
