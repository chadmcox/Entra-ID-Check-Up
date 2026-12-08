<#PSScriptInfo
.VERSION 2026.12
.GUID 2934b95b-483b-443b-b465-2e51a0007758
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
Use gallery apps for single sign-on where possible.
url: https://learn.microsoft.com/entra/identity/enterprise-apps/add-application-portal
#>
<#
.SYNOPSIS
Use gallery apps for single sign-on where possible (EID-109)
.DESCRIPTION
Gallery integrations are easier to configure correctly and often support provisioning. This counts non-gallery apps.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Application.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-109.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-109" @args; return }
$script:checks["EID-109"] = { New-Result "Review" "$(@(Get-ThirdPartySp | Where-Object { $_.preferredSingleSignOnMode -and $_.tags -match 'CustomAppSingleSignOn|NonGallery' }).Count) non-gallery single sign-on apps." }
