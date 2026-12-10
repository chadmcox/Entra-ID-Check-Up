<#PSScriptInfo
.VERSION 2026.12
.GUID b9ddba4e-2e57-4b7a-9a64-9a4235e2d66b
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
Limit apps with access to every mailbox.
url: https://learn.microsoft.com/exchange/permissions-exo/application-rbac
#>
<#
.SYNOPSIS
Limit apps with access to every mailbox (EID-141)
.DESCRIPTION
Application mail permissions reach all mailboxes without a signed-in user. This checks Microsoft Graph and Office 365 Exchange Online.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Application.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-141.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-141" @args; return }
$script:checks["EID-141"] = { Test-None (Get-SpName @(@(Get-GraphAppRole "^(Mail\.|MailboxSettings\.)") + @(Get-GraphAppRole "^(full_access_as_app|Mail\.|MailboxSettings\.|EWS\.)" "00000002-0000-0ff1-ce00-000000000000")).principalId) "Review" }
