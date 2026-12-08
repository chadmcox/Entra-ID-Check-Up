# EID-060: Noncompliant devices are remediated
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-060" @args; return }
$script:checks["EID-060"] = { Test-None (Get-Data devices | Where-Object { $_.isManaged -and $_.isCompliant -eq $false -and $_.accountEnabled }) }
