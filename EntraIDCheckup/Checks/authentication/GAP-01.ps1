# GAP-01: SMS and voice users are migrated before Microsoft-provided delivery retires (Feb 1, 2027; Jul 1, 2027 for Global Administrators and external users)
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-01" @args; return }
$script:checks["GAP-01"] = { Test-None (Get-Data registration | Where-Object { $_.methodsRegistered -match "mobilePhone|officePhone|alternateMobilePhone" -and -not ($_.methodsRegistered -match "microsoftAuthenticator|fido2|passKey|windowsHello|softwareOneTimePasscode") }) }
