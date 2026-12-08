# EID-170: Synced users without MFA are protected
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-170" @args; return }
$script:checks["EID-170"] = { if (-not (Test-Hybrid)) { return Skip-Cloud }; $no = @(Get-Data registration | Where-Object { -not $_.isMfaRegistered }).id; Test-None (Get-MemberUser | Where-Object { $_.accountEnabled -and $_.onPremisesSyncEnabled -and $_.id -in $no -and (Test-Old $_.lastPasswordChangeDateTime 365) }) }
