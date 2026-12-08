<#PSScriptInfo
.VERSION 2026.12
.GUID ae1cdb58-afd9-42de-9751-11a394e79264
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
Runs one check and records its result.
url: Microsoft Graph authentication commands - https://learn.microsoft.com/powershell/microsoftgraph/authentication-commands
#>
# Returns why a check must not run this time, or nothing.
function Get-SkipReason {
    param($Item)
    if ($Item.Clouds -and $Environment -ne $Item.Clouds) { return "Not available in $Environment ($($Item.Clouds) only)." }
    $blocked = @($Item.Scopes -split " " | Where-Object { $_ -in $script:skippedScope })
    if ($blocked) { "Skipped by a -Skip switch: needs $($blocked -join ', ')." }
}
function Invoke-Check {
    param([Parameter(ValueFromPipeline)]$Item)
    process {
        $file = Join-Path $resultPath "$($Item.Id).json"
        $skip = Get-SkipReason $Item
        if (-not $skip -and (Test-Path $file)) {
            $saved = Get-Content -Path $file -Raw | ConvertFrom-Json
            if ($saved.Status -ne "Error") { return $saved }     # done before; errors are retried
        }
        $result = if ($skip) { New-Result "Skipped" $skip } else { New-Result "Manual" "Not automated. Check by hand." }
        if (-not $skip -and $script:checks.ContainsKey($Item.Id)) {
            try {
                # With no agent objects there is nothing to judge: Skipped, not Pass.
                $noAgents = $Item.Id -like "AGT-*" -and $Item.Id -notin "AGT-01", "AGT-30", "AGT-31" -and
                    -not (@(Get-Data blueprints) + @(Get-Data agents) + @(Get-Data bpprincipals))
                $result = if ($noAgents) { New-Result "Skipped" "No agent identity objects found." } else { & $script:checks[$Item.Id] | Select-Object -Last 1 }
            }
            catch { $result = New-Result "Error" $_.Exception.Message }
            if ($null -eq $result) { $result = New-Result "Error" "Check returned nothing." }
        }
        Write-Host "$($Item.Id) $($result.Status)"
        $row = $Item | Select-Object Id, Severity, Category, Title,
            @{ n = "Status";   e = { $result.Status } },
            @{ n = "Evidence"; e = { [string]$result.Evidence } },
            Description, Action, Reference, Baselines
        if (-not $skip) { Save-Json -Value $row -Path $file }   # a switch-skipped check must run next time
        $row
    }
}
