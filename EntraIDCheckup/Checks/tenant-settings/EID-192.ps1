# EID-192: Identity Secure Score gaps are tracked
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-192" @args; return }
$script:checks["EID-192"] = { New-Result "Review" "Secure Score: $((Invoke-GraphPage 'security/secureScores?$top=1').value | ForEach-Object { "$($_.currentScore) of $($_.maxScore)" })" }
