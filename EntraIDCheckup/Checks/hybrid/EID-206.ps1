# EID-206: Cloud password validation is off in federated tenants
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-206" @args; return }
$script:checks["EID-206"] = {
    if (-not (Get-Data domains | Where-Object { $_.authenticationType -eq "Federated" })) { return New-Result "Skipped" "No federated domains." }
    Test-None (Get-Data hrd | Where-Object { ($_.definition -join "") -match '"AllowCloudPasswordValidation"\s*:\s*true' })
}
