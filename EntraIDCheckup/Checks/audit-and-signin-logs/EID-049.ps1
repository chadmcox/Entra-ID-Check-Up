# EID-049: Applications with high sign-in failure rates are investigated
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-049" @args; return }
$script:checks["EID-049"] = { New-Result "Review" "Review the application sign-in failure report: $(@(Get-GraphItem 'reports/getAzureADApplicationSignInSummary(period=''D30'')' | Where-Object { $_.successPercentage -lt 30 -and $_.failedSignInCount -gt 4 } | ForEach-Object { $_.appDisplayName }) -join '; ')" }
