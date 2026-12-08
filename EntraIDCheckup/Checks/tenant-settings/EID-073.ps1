<#PSScriptInfo
.VERSION 2026.12
.GUID c27a4493-91db-4c60-998e-920b188569ad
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
Stop forcing cloud passwords to expire.
url: https://learn.microsoft.com/microsoft-365/admin/misc/password-policy-recommendations
#>
<#
.SYNOPSIS
Stop forcing cloud passwords to expire (EID-073)
.DESCRIPTION
Forced rotation leads to weaker, predictable passwords when MFA is in place. Some regulated profiles still require it.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Domain.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-073.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-073" @args; return }
$script:checks["EID-073"] = { Test-None (Get-Data domains | Where-Object { $_.authenticationType -eq "Managed" -and $_.isVerified -and $_.passwordValidityPeriodInDays -and $_.passwordValidityPeriodInDays -ne 2147483647 }) }
