# GAP-28: Users cannot recover BitLocker keys without a documented need
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-28" @args; return }
$script:checks["GAP-28"] = { $v = (Get-DefaultPermission).allowedToReadBitlockerKeysForOwnedDevice; Test-Pass (-not $v) "allowedToReadBitlockerKeysForOwnedDevice=$v" }
