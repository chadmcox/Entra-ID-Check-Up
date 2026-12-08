# AGT-18: Agents hold no user-consented delegated permissions outside approval
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-18" @args; return }
$script:checks["AGT-18"] = { $ids = Get-AgentIdList; Test-None (Get-Data grants | Where-Object { $_.clientId -in $ids -and $_.consentType -eq "Principal" } | ForEach-Object { "$($_.clientId): $($_.scope)" }) "Review" }
