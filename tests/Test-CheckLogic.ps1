<#PSScriptInfo
.VERSION 2026.12
.GUID a91bf514-08f9-4537-b7e2-3a8eb413deb8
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
Runs the changed checks against small fake Graph scenarios and checks each status; no sign-in.
url: Microsoft Graph authentication commands - https://learn.microsoft.com/powershell/microsoftgraph/authentication-commands
#>
# Scenario tests for EID-065, EID-061, EID-197 and XTAP-31. Replaces the Graph cmdlets with local fakes, so nothing contacts a tenant.
# All IDs are placeholders, except Microsoft's built-in role template IDs and the Microsoft accounts tenant ID, which are the same in every tenant.
# Run in a new PowerShell session: .\tests\Test-CheckLogic.ps1
param([string]$ModulePath = (Join-Path $PSScriptRoot "../EntraIDCheckup"))
$ErrorActionPreference = "Stop"

function global:Get-MgEnvironment { param($Name) '{"Name":"Global","GraphEndpoint":"https://graph.example.test"}' | ConvertFrom-Json }
function global:Connect-MgGraph { param($Environment, $TenantId, $ClientId, $CertificateThumbprint, [string[]]$Scopes, [switch]$NoWelcome) }
function global:Invoke-MgGraphRequest {
    param($Method, $Uri, $OutputType, $Headers)
    $hit = $global:fake.Keys | Where-Object { $Uri -match $_ } | Select-Object -First 1
    $json = if ($Uri -match '/organization') { '{"value":[{"id":"tenant-mock"}]}' } elseif ($hit) { $global:fake[$hit] } else { '{"value":[]}' }
    $json | ConvertFrom-Json
}

Import-Module (Join-Path $ModulePath "EntraIDCheckup.psd1") -Force
$root = Join-Path ([System.IO.Path]::GetTempPath()) "checkup-logic-$(Get-Date -Format yyyyMMdd-HHmmssfff)"
$ga = "62e90394-69f5-4237-9190-012177145e10"
$pra = "e8611ab8-c189-46e8-94e1-60213ab1f814"
$msa = "9188040d-6c67-4c5b-b112-36a304b66dad"

function Test-Scenario {
    param([string]$CheckId, [string]$Name, [string]$Expected, [hashtable]$Data)
    $global:fake = [ordered]@{}
    $Data.GetEnumerator() | ForEach-Object { $global:fake[$_.Key] = $_.Value }
    $run = Join-Path $root "$CheckId-$($Name -replace '\W', '-')"
    Invoke-EntraIDCheckup -Environment Global -RunPath $run -CheckId $CheckId *> $null
    $row = Import-Csv (Join-Path $run "results.csv") | Where-Object Id -eq $CheckId
    $Name | Select-Object @{ n = "Check"; e = { $CheckId } }, @{ n = "Scenario"; e = { $_ } }, @{ n = "Expected"; e = { $Expected } },
        @{ n = "Actual"; e = { $row.Status } }, @{ n = "Result"; e = { if ($row.Status -eq $Expected) { "PASS" } else { "FAIL" } } }, @{ n = "Evidence"; e = { $row.Evidence } }
}
function New-PimPolicy {
    param($RoleId, [string[]]$Enabled = @(), $ContextClaim, $Approvers)
    $rules = @(@{ id = "Enablement_EndUser_Assignment"; enabledRules = $Enabled })
    if ($ContextClaim) { $rules = @($rules) + @(@{ id = "AuthenticationContext_EndUser_Assignment"; isEnabled = $true; claimValue = $ContextClaim }) }
    if ($Approvers) { $rules = @($rules) + @(@{ id = "Approval_EndUser_Assignment"; setting = @{ isApprovalRequired = $true; approvalStages = @(@{ primaryApprovers = $Approvers }) } }) }
    @{ roleDefinitionId = $RoleId; policy = @{ rules = $rules } }
}
function ConvertTo-Page { param($Item) ConvertTo-Json -Depth 12 -InputObject @{ value = @($Item) } }
function New-CaPolicy { param($State = "enabled", $Claim, $ExcludeGroup) ConvertTo-Page @(@{ id = "ca1"; displayName = "Policy"; state = $State; conditions = @{ users = @{ includeUsers = @("All"); excludeGroups = @($ExcludeGroup | Where-Object { $_ }) }; applications = @{ includeApplications = @(); includeAuthenticationContextClassReferences = @($Claim | Where-Object { $_ }) } }; grantControls = @{ builtInControls = @("mfa") } }) }

$results = @(
    # EID-065: MFA on activation, per role, or an authentication context enforced by Conditional Access.
    Test-Scenario EID-065 "MFA on activation" Pass @{ 'roleManagementPolicyAssignments' = ConvertTo-Page @((New-PimPolicy $ga "MultiFactorAuthentication"), (New-PimPolicy $pra "MultiFactorAuthentication")) }
    Test-Scenario EID-065 "One role without MFA or context" Fail @{ 'roleManagementPolicyAssignments' = ConvertTo-Page @((New-PimPolicy $ga "MultiFactorAuthentication"), (New-PimPolicy $pra "Justification")) }
    Test-Scenario EID-065 "Context on another role does not cover this one" Fail @{ 'roleManagementPolicyAssignments' = ConvertTo-Page @((New-PimPolicy $ga -ContextClaim "c1"), (New-PimPolicy $pra)); 'conditionalAccess/policies' = New-CaPolicy -Claim "c1" }
    Test-Scenario EID-065 "Context with enabled MFA policy" Pass @{ 'roleManagementPolicyAssignments' = ConvertTo-Page @(New-PimPolicy $ga -ContextClaim "c1"); 'conditionalAccess/policies' = New-CaPolicy -Claim "c1" }
    Test-Scenario EID-065 "Context with report-only policy" Fail @{ 'roleManagementPolicyAssignments' = ConvertTo-Page @(New-PimPolicy $ga -ContextClaim "c1"); 'conditionalAccess/policies' = New-CaPolicy -State "enabledForReportingButNotEnforced" -Claim "c1" }
    Test-Scenario EID-065 "Context with no policy (PIM falls back to MFA)" Pass @{ 'roleManagementPolicyAssignments' = ConvertTo-Page @(New-PimPolicy $ga -ContextClaim "c1") }

    # EID-061: distinct users who can approve.
    $members = 'groups\?\$select=id&\$expand=members'
    $twoUsers = ConvertTo-Page @(@{ id = "g1"; members = @(@{ '@odata.type' = "#microsoft.graph.user"; id = "u1" }, @{ '@odata.type' = "#microsoft.graph.user"; id = "u2" }) })
    $userAndApp = ConvertTo-Page @(@{ id = "g1"; members = @(@{ '@odata.type' = "#microsoft.graph.user"; id = "u1" }, @{ '@odata.type' = "#microsoft.graph.servicePrincipal"; id = "s1" }) })
    Test-Scenario EID-061 "Group with two users" Pass @{ 'roleManagementPolicyAssignments' = ConvertTo-Page @(New-PimPolicy $ga -Approvers @(@{ groupId = "g1" })); $members = $twoUsers }
    Test-Scenario EID-061 "Group with one user and one app" Review @{ 'roleManagementPolicyAssignments' = ConvertTo-Page @(New-PimPolicy $ga -Approvers @(@{ groupId = "g1" })); $members = $userAndApp }
    Test-Scenario EID-061 "Same user direct and in group" Review @{ 'roleManagementPolicyAssignments' = ConvertTo-Page @(New-PimPolicy $ga -Approvers @(@{ userId = "u1" }, @{ groupId = "g1" })); $members = $userAndApp }
    Test-Scenario EID-061 "Two single users" Pass @{ 'roleManagementPolicyAssignments' = ConvertTo-Page @(New-PimPolicy $ga -Approvers @(@{ userId = "u1" }, @{ userId = "u2" })) }

    # EID-197: a recurring, full-membership review of each exclusion group.
    $base = @{ 'conditionalAccess/policies' = New-CaPolicy -ExcludeGroup "g1"; 'groups\?\$select=id,displayName' = ConvertTo-Page @(@{ id = "g1"; displayName = "CA exclusions"; securityEnabled = $true; groupTypes = @() }) }
    $weekly = @{ pattern = @{ type = "weekly"; interval = 1 }; range = @{ type = "noEnd"; startDate = "2026-01-01" } }
    $once = @{ pattern = $null; range = @{ type = "numbered"; numberOfOccurrences = 0; startDate = "2026-01-01" } }
    $reviewCases = @(
        @("Recurring transitive members", "Pass", @{ status = "InProgress"; scope = @{ '@odata.type' = "#microsoft.graph.accessReviewQueryScope"; query = "/groups/g1/transitiveMembers" }; settings = @{ recurrence = $weekly } }),
        @("Recurring relative scope on the group", "Pass", @{ status = "InProgress"; instanceEnumerationScope = @{ query = "/groups/g1" }; scope = @{ query = "./members" }; settings = @{ recurrence = $weekly } }),
        @("Inactive users only", "Fail", @{ status = "InProgress"; scope = @{ '@odata.type' = "#microsoft.graph.accessReviewInactiveUsersQueryScope"; inactiveDuration = "P30D"; query = "/groups/g1/transitiveMembers" }; settings = @{ recurrence = $weekly } }),
        @("Guests only", "Fail", @{ status = "InProgress"; scope = @{ query = "/groups/g1/transitiveMembers/?`$filter=(userType eq 'Guest')" }; settings = @{ recurrence = $weekly } }),
        @("One-time review", "Fail", @{ status = "InProgress"; scope = @{ query = "/groups/g1/transitiveMembers" }; settings = @{ recurrence = $once } }),
        @("Recurring but completed", "Fail", @{ status = "Completed"; scope = @{ query = "/groups/g1/transitiveMembers" }; settings = @{ recurrence = $weekly } })
    )
    $reviewCases | ForEach-Object {
        $data = $base.Clone(); $data['accessReviews/definitions'] = ConvertTo-Page @($_[2])
        Test-Scenario EID-197 $_[0] $_[1] $data
    }

    # XTAP-31: tenant restrictions for personal Microsoft accounts, from the partner entry or inherited from the default.
    $allUsers = @(@{ target = "AllUsers"; targetType = "user" }); $allApps = @(@{ target = "AllApplications"; targetType = "application" })
    $someApps = @(@{ target = "00000000-0000-0000-0000-000000000001"; targetType = "application" })
    function New-Tr { param($User, $App, $AppTarget) @{ usersAndGroups = @{ accessType = $User; targets = $allUsers }; applications = @{ accessType = $App; targets = $AppTarget } } }
    $partners = 'crossTenantAccessPolicy/partners$'
    Test-Scenario XTAP-31 "Inherited default blocks all" Review @{ 'crossTenantAccessPolicy/default' = ConvertTo-Json -Depth 8 @{ tenantRestrictions = New-Tr blocked blocked $allApps }; $partners = ConvertTo-Page @(@{ tenantId = $msa; tenantRestrictions = $null }) }
    Test-Scenario XTAP-31 "No entry, default allows all" Fail @{ 'crossTenantAccessPolicy/default' = ConvertTo-Json -Depth 8 @{ tenantRestrictions = New-Tr allowed allowed $allApps } }
    Test-Scenario XTAP-31 "Entry blocks only listed apps" Fail @{ 'crossTenantAccessPolicy/default' = ConvertTo-Json -Depth 8 @{ tenantRestrictions = New-Tr blocked blocked $allApps }; $partners = ConvertTo-Page @(@{ tenantId = $msa; tenantRestrictions = New-Tr blocked blocked $someApps }) }
    Test-Scenario XTAP-31 "Entry allows only listed apps" Review @{ 'crossTenantAccessPolicy/default' = ConvertTo-Json -Depth 8 @{ tenantRestrictions = New-Tr allowed allowed $allApps }; $partners = ConvertTo-Page @(@{ tenantId = $msa; tenantRestrictions = New-Tr allowed allowed $someApps }) }
)
"scenarios=$($results.Count)"
$results | Select-Object Check, Scenario, Expected, Actual, Result | Format-Table -AutoSize | Out-String -Width 200 | Write-Output
$results | Where-Object Result -eq "FAIL" | ForEach-Object { "FAILED $($_.Check) '$($_.Scenario)': $($_.Evidence)" }
"passed=$(@($results | Where-Object Result -eq 'PASS').Count) failed=$(@($results | Where-Object Result -eq 'FAIL').Count)"
Remove-Item $root -Recurse -Force
