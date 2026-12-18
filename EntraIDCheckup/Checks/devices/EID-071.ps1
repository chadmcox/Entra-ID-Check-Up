<#PSScriptInfo
.VERSION 2026.12
.GUID 28e6ba97-f4fe-40cc-9f7f-c41c2720ec3b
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
Retire unsupported operating systems.
url: https://learn.microsoft.com/windows/release-health/supported-versions-windows-client
#>
<#
.SYNOPSIS
Retire unsupported operating systems (EID-071)
.DESCRIPTION
Unsupported systems get no security updates. This lists enabled Windows devices seen in the last 180 days that run Windows 8.1 or older or Windows Server 2012 R2 or older or Windows 10 (support ended Oct 14 2025). Windows 10 builds 14393 and 17763 and 19044 are skipped because they can be Long-Term Servicing releases that are still supported. Windows 10 devices on paid Extended Security Updates still appear.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: Device.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-071.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-071" @args; return }
$script:checks["EID-071"] = {
    $unsupported = @(Get-Data devices | Where-Object {
        $_.accountEnabled -and -not (Test-Old $_.approximateLastSignInDateTime 180) -and $_.operatingSystem -match '^Windows' -and (
            $_.operatingSystem -match 'Windows Server (2003|2008|2012)' -or
            ($_.operatingSystemVersion -match '^(\d+)\.(\d+)\.(\d+)' -and ([int]$Matches[1] -lt 10 -or ($_.operatingSystem -eq 'Windows' -and [int]$Matches[1] -eq 10 -and [int]$Matches[3] -lt 22000 -and $Matches[3] -notin '14393', '17763', '19044')))
        )
    })
    Test-None $unsupported
}
