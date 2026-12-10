<#PSScriptInfo
.VERSION 2026.12
.GUID d2e76b8b-f276-4499-801d-b9233b11c4d5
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
Runs the module against fake Graph data; no sign-in.
url: Microsoft Graph authentication commands - https://learn.microsoft.com/powershell/microsoftgraph/authentication-commands
#>
# Test harness. Replaces the Graph cmdlets with local fakes, so nothing contacts a tenant.
# Run in a new PowerShell session: .\tests\Test-MockRun.ps1
param([string]$ModulePath = (Join-Path $PSScriptRoot "../EntraIDCheckup"))
$ErrorActionPreference = "Stop"

function global:Get-MgEnvironment { param($Name) '{"Name":"Global","GraphEndpoint":"https://graph.example.test"}' | ConvertFrom-Json }
function global:Connect-MgGraph {
    param($Environment, $TenantId, $ClientId, $CertificateThumbprint, [string[]]$Scopes, [switch]$NoWelcome)
    Write-Host "MOCK CONNECT environment=$Environment scopes=$($Scopes.Count): $($Scopes -join ',')"
}
function global:Invoke-MgGraphRequest {
    param($Method, $Uri, $OutputType, $Headers, $Body, $ContentType)
    if ($Method -eq "POST" -and $Uri -like '*/$batch') { return '{"responses":[]}' | ConvertFrom-Json }
    if ($Method -ne "GET") { throw "mock: unexpected method $Method" }
    if ($Uri -notlike "https://graph.example.test/beta/*") { throw "mock: unexpected URI $Uri" }
    $json = switch -regex ($Uri) {
        '/organization'                   { '{"value":[{"id":"tenant-mock","onPremisesSyncEnabled":true}]}'; break }
        'conditionalAccess/policies'      { '{"value":[{"id":"p1","displayName":"Require MFA <all>","state":"enabled","conditions":{"users":{"includeUsers":["All"]},"applications":{"includeApplications":["All"]},"clientAppTypes":["all"]},"grantControls":{"builtInControls":["mfa"]}}]}'; break }
        'crossTenantAccessPolicy/default' { '{"isServiceDefault":true,"inboundTrust":{"isMfaAccepted":false},"b2bDirectConnectInbound":{"usersAndGroups":{"accessType":"blocked"},"applications":{"accessType":"blocked"}}}'; break }
        'users\?\$select'                 { if ($Uri -match 'skiptoken') { '{"value":[{"id":"u2","userType":"Guest","accountEnabled":true}]}' } else { '{"value":[{"id":"u1","userType":"Member","accountEnabled":true}],"@odata.nextLink":"https://graph.example.test/beta/users?$select=id&$skiptoken=x"}' }; break }
        'riskDetections'                  { throw "Response status code does not indicate success: Forbidden (403)." }
        default                           { '{"value":[]}' }
    }
    $json | ConvertFrom-Json
}

Import-Module (Join-Path $ModulePath "EntraIDCheckup.psd1") -Force
$run = Join-Path ([System.IO.Path]::GetTempPath()) "checkup-mock-$(Get-Date -Format yyyyMMdd-HHmmssfff)"
$catalog = @(Get-EntraIDCheck)
Invoke-EntraIDCheckup -Environment Global -RunPath $run | Out-String | Write-Host
$results = @(Import-Csv (Join-Path $run "results.csv"))
"catalog=$($catalog.Count) automated=$(@($catalog | Where-Object Automated).Count) results=$($results.Count)"
$results | Group-Object Status -NoElement | Sort-Object Name | ForEach-Object { "$($_.Name)=$($_.Count)" }
$results | Where-Object { $_.Evidence -match 'is not recognized|Cannot find|Cannot index|null-valued|unexpected URI|returned nothing' } |
    Select-Object -First 10 | ForEach-Object { "CODE ERROR $($_.Id): $($_.Evidence)" }
# Second run in the same session: the module must not reuse the first run's state.
Invoke-EntraIDCheckup -Environment Global -RunPath "$run-2" -Object cross-tenant-access | Out-String | Write-Host
"object run=$(@(Import-Csv (Join-Path "$run-2" 'results.csv')).Count)"
$single = Get-ChildItem (Join-Path $ModulePath "Checks") -Filter "XTAP-01.ps1" -Recurse
& $single.FullName -Environment Global | Out-String | Write-Host
# -Skip switches must skip and must not ask for the scope.
Invoke-EntraIDCheckup -Environment USGov -RunPath "$run-3" -SkipSignInData -SkipIdentityProtection -SkipGovernance -SkipAgentIdentity | Out-String | Write-Host
"skip run=$((Import-Csv (Join-Path "$run-3" 'results.csv') | Group-Object Status -NoElement | ForEach-Object { "$($_.Name)=$($_.Count)" }) -join ' ')"
$results | Where-Object Status -eq "Error" | Group-Object { ($_.Evidence -replace 'https://\S+', 'URI') -replace "'.*?'", "'X'" } |
    Sort-Object Count -Descending | ForEach-Object { "Expected from fake data: $($_.Count) x $($_.Name)" }
Remove-Item $run, "$run-2", "$run-3" -Recurse -Force
