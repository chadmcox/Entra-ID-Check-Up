# EID-122: App policies align with app assignment groups
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-122" @args; return }
$script:checks["EID-122"] = { New-Result "Review" "Compare app assignment groups with policy include groups for $(@(Get-Policy | Where-Object { -not (Test-AllApps $_) }).Count) app-scoped policies." }
