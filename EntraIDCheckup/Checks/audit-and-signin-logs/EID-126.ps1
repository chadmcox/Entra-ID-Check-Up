# EID-126: Hybrid Exchange sign-ins have no service principal name errors
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-126" @args; return }
$script:checks["EID-126"] = { $n = @(Get-SignIn "status/errorCode eq 500011").Count; Test-Pass ($n -le 100) "$n sign-ins with error 500011 in 3 days." }
