<#PSScriptInfo
.VERSION 2026.12
.GUID 7b655584-5858-4bb0-bd7c-871215724d17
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
Block sign-in on shared mailbox accounts.
url: https://learn.microsoft.com/entra/architecture/security-operations-user-accounts
#>
<#
.SYNOPSIS
Block sign-in on shared mailbox accounts (EID-207)
.DESCRIPTION
A shared mailbox account with a password is an unmonitored way in. This lists enabled accounts whose mailbox is a shared mailbox.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: User.Read.All MailboxSettings.Read; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-207.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-207" @args; return }
$script:checks["EID-207"] = {
    $candidate = @(Get-MemberUser | Where-Object { $_.accountEnabled -and $_.mail -and -not $_.assignedLicenses })
    $failed = 0
    $shared = @($candidate | Where-Object { try { (Invoke-GraphPage "users/$($_.id)/mailboxSettings?`$select=userPurpose").userPurpose -eq "shared" } catch { $failed++; $false } })
    if ($candidate.Count -and $failed -eq $candidate.Count) { throw "Could not read mailbox settings. Check MailboxSettings.Read." }
    Test-None $shared
}
