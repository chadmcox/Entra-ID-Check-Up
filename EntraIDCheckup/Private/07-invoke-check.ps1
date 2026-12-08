function Invoke-Check {
    param([Parameter(ValueFromPipeline)]$Item)
    process {
        $file = Join-Path $resultPath "$($Item.Id).json"
        if (Test-Path $file) {
            $saved = Get-Content -Path $file -Raw | ConvertFrom-Json
            if ($saved.Status -ne "Error") { return $saved }     # done before; errors are retried
        }
        $result = @{ Status = "Manual"; Evidence = "Not automated. Assess by interview or portal review." }
        if ($script:checks.ContainsKey($Item.Id)) {
            try {
                # With no agent objects there is nothing to judge: Skipped, not Pass.
                $noAgents = $Item.Id -like "AGT-*" -and $Item.Id -notin "AGT-01", "AGT-30", "AGT-31" -and
                    -not (@(Get-Data blueprints) + @(Get-Data agents) + @(Get-Data bpprincipals))
                $result = if ($noAgents) { New-Result "Skipped" "No agent identity objects found." } else { & $script:checks[$Item.Id] | Select-Object -Last 1 }
            }
            catch { $result = @{ Status = "Error"; Evidence = $_.Exception.Message } }
            if ($null -eq $result) { $result = @{ Status = "Error"; Evidence = "Check returned nothing." } }
        }
        Write-Host "$($Item.Id) $($result.Status)"
        $row = $Item | Select-Object Id, Severity, Category, Title,
            @{ n = "Status";   e = { $result.Status } },
            @{ n = "Evidence"; e = { [string]$result.Evidence } },
            Recommendation
        Save-Json -Value $row -Path $file
        $row
    }
}
