# EID-031: Cloud groups have owners
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-031" @args; return }
$script:checks["EID-031"] = { $none = @(Get-Data groupowners | Where-Object { -not $_.owners }).id; Test-None (Get-Data groups | Where-Object { $_.id -in $none -and -not $_.onPremisesSyncEnabled }) }
