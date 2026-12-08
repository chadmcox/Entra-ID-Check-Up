<#PSScriptInfo
.VERSION 2026.12
.GUID 6dc2b929-af49-4747-b62e-5eac90fbfaed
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
Lists the checks in the Entra ID Checkup module.
url: Microsoft Entra documentation - https://learn.microsoft.com/entra/
#>
function Get-EntraIDCheck {
    <#
    .SYNOPSIS
        Lists checks. Reads local files only; no sign-in.
    .NOTES
        Graph scopes: none. Entra role: none.
    .EXAMPLE
        Get-EntraIDCheck | Where-Object Object -eq "agent-identities"
    #>
    [CmdletBinding()]
    param()

    $ErrorActionPreference = "Stop"

    $folder = @{}
    Get-ChildItem -Path (Join-Path $script:moduleRoot "Checks") -Filter "*.ps1" -Recurse |
        ForEach-Object { $folder[$_.BaseName] = $_.Directory.Name }
    Import-Csv -Path (Join-Path $script:moduleRoot "catalog.csv") |
        Select-Object Id, Severity, Category, Title,
            @{ n = "Object";    e = { $folder[$_.Id] } },
            @{ n = "Automated"; e = { $folder.ContainsKey($_.Id) } },
            Description, Action, Reference, Baselines, Scopes, Clouds
}
