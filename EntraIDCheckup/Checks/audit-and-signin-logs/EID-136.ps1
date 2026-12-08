<#PSScriptInfo
.VERSION 2026.12
.GUID 6f0b94d7-25e8-49da-931e-239814a17b97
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
Stop remaining legacy authentication sign-ins.
url: https://learn.microsoft.com/entra/identity/conditional-access/policy-block-legacy-authentication
#>
<#
.SYNOPSIS
Stop remaining legacy authentication sign-ins (EID-136)
.DESCRIPTION
Successful legacy sign-ins in the last 3 days mean these clients bypass MFA.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: AuditLog.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-136.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-136" @args; return }
$script:checks["EID-136"] = { Test-None (Get-SignIn "status/errorCode eq 0 and (clientAppUsed eq 'IMAP4' or clientAppUsed eq 'POP3' or clientAppUsed eq 'Authenticated SMTP' or clientAppUsed eq 'Exchange ActiveSync' or clientAppUsed eq 'Other clients')" | ForEach-Object { "$($_.userPrincipalName) via $($_.clientAppUsed)" } | Sort-Object -Unique) }
