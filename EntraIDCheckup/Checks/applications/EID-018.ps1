# EID-018: Applications have accountable owners
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-018" @args; return }
$script:checks["EID-018"] = { $none = @(Get-Data appowners | Where-Object { -not $_.owners }); Test-None $none }
