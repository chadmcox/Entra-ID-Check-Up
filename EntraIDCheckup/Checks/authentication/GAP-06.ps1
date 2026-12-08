<#PSScriptInfo
.VERSION 2026.12
.GUID b116b064-555a-4311-960e-ccfb4ee89a85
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
Set smart lockout to your chosen limits.
url: https://learn.microsoft.com/entra/identity/authentication/howto-password-smart-lockout
#>
<#
.SYNOPSIS
Set smart lockout to your chosen limits (GAP-06)
.DESCRIPTION
Lockout slows password guessing. This expects a threshold of 10 or lower and at least 60 seconds.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: GroupSettings.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\GAP-06.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "GAP-06" @args; return }
$script:checks["GAP-06"] = { $t = Get-Setting "Password Rule Settings" "LockoutThreshold"; $d = Get-Setting "Password Rule Settings" "LockoutDurationInSeconds"; Test-Pass ((-not $t -or [int]$t -le 10) -and (-not $d -or [int]$d -ge 60)) "threshold=$t; duration=$d (blank means default)." }
