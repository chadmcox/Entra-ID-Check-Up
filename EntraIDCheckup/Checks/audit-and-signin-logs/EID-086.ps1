<#PSScriptInfo
.VERSION 2026.12
.GUID 6adcaa17-29fb-4f63-9e36-82e7fdedb552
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
Verify recent consent grants.
url: https://learn.microsoft.com/security/zero-trust/security-operations-playbook-app-consent
#>
<#
.SYNOPSIS
Verify recent consent grants (EID-086)
.DESCRIPTION
New admin consents can be the first sign of a consent phishing attack. This lists admin consents from the last 7 days.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: AuditLog.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-086.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-086" @args; return }
$script:checks["EID-086"] = { Test-None (Get-AuditSummary (Get-Audit "activityDisplayName eq 'Consent to application'" | Where-Object { $_.targetResources.modifiedProperties | Where-Object { $_.displayName -eq "ConsentContext.IsAdminConsent" -and $_.newValue -match "True" } })) "Review" }
