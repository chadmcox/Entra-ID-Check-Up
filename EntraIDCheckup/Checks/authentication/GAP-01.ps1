<#PSScriptInfo
.VERSION 2026.12
.GUID d2d2c321-76f9-4fce-b54a-61c876943460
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
Move users off SMS and voice before Microsoft retires them.
url: https://learn.microsoft.com/entra/identity/authentication/concept-sms-voice-retirement
#>
<#
.SYNOPSIS
Move users off SMS and voice before Microsoft retires them (GAP-01)
.DESCRIPTION
Microsoft-provided SMS and voice start retiring February 1, 2027 (July 1, 2027 for Global Administrators and external users). This lists users whose only listed second factor is a phone.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: AuditLog.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\GAP-01.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-01" @args; return }
$script:checks["GAP-01"] = { Test-None (Get-Data registration | Where-Object { $_.methodsRegistered -match "mobilePhone|officePhone|alternateMobilePhone" -and -not ($_.methodsRegistered -match "microsoftAuthenticator|fido2|passKey|windowsHello|softwareOneTimePasscode") }) }
