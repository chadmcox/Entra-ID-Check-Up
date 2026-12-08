# EID-093: Directory read permission for members stays at default
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-093" @args; return }
$script:checks["EID-093"] = { Test-Pass ([bool](Get-DefaultPermission).allowedToReadOtherUsers) "allowedToReadOtherUsers=$((Get-DefaultPermission).allowedToReadOtherUsers)" }
