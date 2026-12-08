<#PSScriptInfo
.VERSION 2026.12
.GUID e39b17e2-0232-40e1-9a6a-9890a37f18c5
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
Manage local admin passwords with LAPS.
url: https://learn.microsoft.com/entra/identity/devices/howto-manage-local-admin-passwords
#>
<#
.SYNOPSIS
Manage local admin passwords with LAPS (GAP-27)
.DESCRIPTION
Shared local admin passwords let attackers move between devices. LAPS is Windows Local Administrator Password Solution.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Policy.Read.DeviceConfiguration; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\GAP-27.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-27" @args; return }
$script:checks["GAP-27"] = { Test-Pass ([bool](Get-Data devicepolicy).localAdminPassword.isEnabled) "LAPS=$((Get-Data devicepolicy).localAdminPassword.isEnabled). Review local administrator settings too." }
