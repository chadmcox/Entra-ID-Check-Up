<#PSScriptInfo
.VERSION 2026.12
.GUID 424e8f68-86b1-4e5d-8da0-97f832e359a8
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
Review apps that several users consented to.
url: https://learn.microsoft.com/security/zero-trust/security-operations-playbook-app-consent
#>
<#
.SYNOPSIS
Review apps that several users consented to (EID-042)
.DESCRIPTION
An app many users consented to may be spreading through consent phishing, or may need an admin decision.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Application.Read.All Directory.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-042.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-042" @args; return }
$script:checks["EID-042"] = { Test-None (Get-SpName @(Get-Grant -ConsentType "Principal" | Group-Object clientId | Where-Object { @($_.Group.principalId | Sort-Object -Unique).Count -gt 1 }).Name) "Review" }
