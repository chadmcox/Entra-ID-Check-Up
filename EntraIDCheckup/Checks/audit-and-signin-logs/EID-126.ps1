<#PSScriptInfo
.VERSION 2026.12
.GUID ddbe9455-b948-456f-97a2-69d66eb6b6a1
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
Investigate "resource not found" sign-in errors.
url: https://learn.microsoft.com/entra/identity-platform/reference-error-codes
#>
<#
.SYNOPSIS
Investigate "resource not found" sign-in errors (EID-126)
.DESCRIPTION
Many error 500011 sign-ins suggest a missing service principal name or a broken client. This flags over 100 in 3 days.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: AuditLog.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-126.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-126" @args; return }
$script:checks["EID-126"] = { $n = @(Get-SignIn "status/errorCode eq 500011").Count; Test-Pass ($n -le 100) "$n sign-ins with error 500011 in 3 days." }
