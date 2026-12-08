# EID-195: Sync cannot take over cloud accounts
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-195" @args; return }
$script:checks["EID-195"] = { if (-not (Test-Hybrid)) { return Skip-Cloud }; $f = (Get-Data onpremsync).features; Test-Pass ($f.blockSoftMatchEnabled -and $f.blockCloudObjectTakeoverThroughHardMatchEnabled) "blockSoftMatch=$($f.blockSoftMatchEnabled); blockHardMatchTakeover=$($f.blockCloudObjectTakeoverThroughHardMatchEnabled)" }
