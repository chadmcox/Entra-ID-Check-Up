# EID-209: Copilot apps require MFA and compliant devices
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-209" @args; return }
$script:checks["EID-209"] = { New-Result "Review" "Confirm MFA and compliant device policies reach the Copilot apps in use. $(@(Get-Policy | Where-Object { (Test-AllUsers $_) -and (Test-AllApps $_) -and (Test-Grant $_ 'compliantDevice') }).Count) all-user, all-app compliant-device policies found." }
