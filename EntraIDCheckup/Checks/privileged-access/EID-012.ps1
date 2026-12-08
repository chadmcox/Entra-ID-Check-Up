# EID-012: At least two Global Administrators exist
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-012" @args; return }
$script:checks["EID-012"] = { $count = @(Get-RoleUser $script:globalAdmin).Count; Test-Pass ($count -ge 2) "$count Global Administrators." }
