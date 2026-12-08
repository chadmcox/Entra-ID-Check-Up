# EID-096: Directory sync ran in the last 24 hours
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-096" @args; return }
$script:checks["EID-096"] = { if (-not (Test-Hybrid)) { return Skip-Cloud }; $t = (Get-Data org).onPremisesLastSyncDateTime; $errors = @(Get-GraphItem "users?`$filter=$([uri]::EscapeDataString('onPremisesProvisioningErrors/any(p:p/category eq ''PropertyConflict'')'))&`$count=true&`$select=id,userPrincipalName"); Test-Pass (-not (Test-Old $t 1) -and -not $errors.Count) "lastSync=$t; provisioning conflicts=$($errors.Count)" }
