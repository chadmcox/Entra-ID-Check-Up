# Test harness. Replaces the Graph cmdlets with local fakes, so nothing contacts a tenant.
# Run in a new PowerShell session: .\tests\Test-MockRun.ps1
param([string]$ModulePath = (Join-Path $PSScriptRoot "../EntraIDCheckup"))
$ErrorActionPreference = "Stop"

function global:Get-MgEnvironment { param($Name) '{"Name":"Global","GraphEndpoint":"https://graph.example.test"}' | ConvertFrom-Json }
function global:Connect-MgGraph {
    param($Environment, $TenantId, $ClientId, $CertificateThumbprint, [string[]]$Scopes, [switch]$NoWelcome)
    Write-Host "MOCK CONNECT environment=$Environment scopes=$($Scopes.Count)"
}
function global:Invoke-MgGraphRequest {
    param($Method, $Uri, $OutputType, $Headers)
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
$results | Where-Object Status -eq "Error" | Group-Object { ($_.Evidence -replace 'https://\S+', 'URI') -replace "'.*?'", "'X'" } |
    Sort-Object Count -Descending | ForEach-Object { "Expected from fake data: $($_.Count) x $($_.Name)" }
Remove-Item $run, "$run-2" -Recurse -Force
