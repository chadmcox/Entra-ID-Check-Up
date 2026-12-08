# EID-068: Role activation duration is limited
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-068" @args; return }
$script:checks["EID-068"] = { Test-None (Get-PimRule "Expiration_EndUser_Assignment" | Where-Object { $_.rule.maximumDuration -and [System.Xml.XmlConvert]::ToTimeSpan($_.rule.maximumDuration).TotalHours -gt 8 }) }
