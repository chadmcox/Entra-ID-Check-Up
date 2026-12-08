# AGT-13: Number of agent identities sharing one blueprint credential is justified
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-13" @args; return }
$script:checks["AGT-13"] = { Test-None (Get-Data agents | Group-Object agentIdentityBlueprintId | Where-Object { $_.Count -gt 20 } | ForEach-Object { "$($_.Name)=$($_.Count)" }) "Review" }
