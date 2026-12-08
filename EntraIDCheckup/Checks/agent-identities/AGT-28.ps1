# AGT-28: Disabled or retired agents keep no access
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "AGT-28" @args; return }
$script:checks["AGT-28"] = { Test-None (Get-Data agents | Where-Object { $_.accountEnabled -eq $false -and (Get-GraphItem "servicePrincipals/$($_.id)/appRoleAssignments") }) }
