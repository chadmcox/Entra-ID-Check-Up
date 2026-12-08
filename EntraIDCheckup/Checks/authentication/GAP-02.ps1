# GAP-02: SMS, voice and email one-time passcode methods are disabled
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-02" @args; return }
$script:checks["GAP-02"] = { Test-None ("Sms", "Voice", "Email" | Where-Object { (Get-Method $_).state -eq "enabled" }) }
