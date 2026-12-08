# XTAP-21: Synchronized and external members hold no privileged access
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "XTAP-21" @args; return }
$script:checks["XTAP-21"] = { $ext = @(Get-Data usersbasic | Where-Object { $_.userType -eq "Member" -and $_.userPrincipalName -match "#EXT#" }); $priv = @(Get-RoleUser).id; Test-None ($ext | Where-Object { $_.id -in $priv }) }
