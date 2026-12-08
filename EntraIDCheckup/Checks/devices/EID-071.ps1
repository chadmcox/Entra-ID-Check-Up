# EID-071: Devices run supported operating systems
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-071" @args; return }
$script:checks["EID-071"] = { New-Result "Review" "Operating systems in use: $((Get-Data devices | Group-Object operatingSystem | ForEach-Object { "$($_.Name)=$($_.Count)" }) -join '; ')" }
