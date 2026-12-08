<#PSScriptInfo
.VERSION 2026.12
.GUID 84698c56-acc0-413d-bb09-c071b4c41614
.AUTHOR Chad Cox
    https://blogs.technet.microsoft.com/chadcox/
    https://github.com/chadmcox
.COMPANYNAME
.COPYRIGHT This Sample Code is provided for the purpose of illustration only and is not
intended to be used in a production environment.  THIS SAMPLE CODE AND ANY
RELATED INFORMATION ARE PROVIDED "AS IS" WITHOUT WARRANTY OF ANY KIND, EITHER
EXPRESSED OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE IMPLIED WARRANTIES OF
MERCHANTABILITY AND/OR FITNESS FOR A PARTICULAR PURPOSE.  We grant You a
nonexclusive, royalty-free right to use and modify the Sample Code and to
reproduce and distribute the object code form of the Sample Code, provided
that You agree: (i) to not use Our name, logo, or trademarks to market Your
software product in which the Sample Code is embedded; (ii) to include a valid
copyright notice on Your software product in which the Sample Code is embedded;
and (iii) to indemnify, hold harmless, and defend Us and Our suppliers from and
against any claims or lawsuits, including attorneys` fees, that arise or result
from the use or distribution of the Sample Code..
.description
Keep directory sync healthy.
url: https://learn.microsoft.com/entra/identity/hybrid/connect/how-to-connect-health-sync
#>
<#
.SYNOPSIS
Keep directory sync healthy (EID-096)
.DESCRIPTION
Stale sync means disabled or changed users keep their old state in the cloud. This checks the last run and property conflicts.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Organization.Read.All, User.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-096.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-096" @args; return }
$script:checks["EID-096"] = { if (-not (Test-Hybrid)) { return Skip-Cloud }; $t = (Get-Data org).onPremisesLastSyncDateTime; $errors = @(Get-GraphItem "users?`$filter=$([uri]::EscapeDataString('onPremisesProvisioningErrors/any(p:p/category eq ''PropertyConflict'')'))&`$count=true&`$select=id,userPrincipalName"); Test-Pass (-not (Test-Old $t 1) -and -not $errors.Count) "lastSync=$t; provisioning conflicts=$($errors.Count)" }
