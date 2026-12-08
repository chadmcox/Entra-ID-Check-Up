# EID-011: Global Administrator count is within the approved maximum
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-011" @args; return }
$script:checks["EID-011"] = { $count = @(Get-RoleUser $script:globalAdmin).Count; Test-Pass ($count -le $MaxGlobalAdmins) "$count Global Administrators (maximum $MaxGlobalAdmins)." }
