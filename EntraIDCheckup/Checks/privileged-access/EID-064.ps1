# EID-064: Role activation sends notifications
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-064" @args; return }
$script:checks["EID-064"] = { Test-None (Get-Data pim | Where-Object { $script:criticalRoles.Contains($_.roleDefinitionId) -and -not ($_.policy.rules | Where-Object { $_.id -like "Notification_*" -and ($_.notificationRecipients -or $_.isDefaultRecipientsEnabled) }) } | ForEach-Object { $script:criticalRoles[$_.roleDefinitionId] }) }
