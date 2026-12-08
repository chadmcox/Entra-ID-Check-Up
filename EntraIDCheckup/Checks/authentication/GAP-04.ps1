# GAP-04: Authenticator shows application and location context
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-04" @args; return }
$script:checks["GAP-04"] = { $f = (Get-Method "MicrosoftAuthenticator").featureSettings; Test-Pass ($f.displayAppInformationRequiredState.state -ne "disabled" -and $f.displayLocationInformationRequiredState.state -ne "disabled") "app=$($f.displayAppInformationRequiredState.state); location=$($f.displayLocationInformationRequiredState.state)" }
