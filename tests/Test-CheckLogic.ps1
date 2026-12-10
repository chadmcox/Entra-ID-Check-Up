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
# Scenario tests for EID-065, EID-066, EID-068, EID-061, EID-197, XTAP-31, the issue 8 fixes (EID-001, XTAP-15, XTAP-29), the checks added or fixed from the finding catalog review, and the report-only note on Conditional Access checks. Replaces the Graph cmdlets with local fakes, so nothing contacts a tenant.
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
    param([string]$CheckId, [string]$Name, [string]$Expected, [hashtable]$Data, [string]$EvidenceMatch = ".", [string[]]$Emergency = @())
    $global:fake = [ordered]@{}
    $Data.GetEnumerator() | ForEach-Object { $global:fake[$_.Key] = $_.Value }
    $run = Join-Path $root "$CheckId-$($Name -replace '\W', '-')"
    Invoke-EntraIDCheckup -Environment Global -RunPath $run -CheckId $CheckId -EmergencyAccountId $Emergency *> $null
    $row = Import-Csv (Join-Path $run "results.csv") | Where-Object Id -eq $CheckId
    $Name | Select-Object @{ n = "Check"; e = { $CheckId } }, @{ n = "Scenario"; e = { $_ } }, @{ n = "Expected"; e = { $Expected } },
        @{ n = "Actual"; e = { $row.Status } }, @{ n = "Result"; e = { if ($row.Status -eq $Expected -and $row.Evidence -match $EvidenceMatch) { "PASS" } else { "FAIL" } } }, @{ n = "Evidence"; e = { $row.Evidence } }
}
function New-PimPolicy {
    param($RoleId, [string[]]$Enabled = @(), $ContextClaim, $Approvers, $Max, $ApprovalRequired)
    $rules = @(@{ id = "Enablement_EndUser_Assignment"; enabledRules = $Enabled })
    if ($Max) { $rules = @($rules) + @(@{ id = "Expiration_EndUser_Assignment"; isExpirationRequired = $true; maximumDuration = $Max }) }
    if ($null -ne $ApprovalRequired) { $rules = @($rules) + @(@{ id = "Approval_EndUser_Assignment"; setting = @{ isApprovalRequired = $ApprovalRequired } }) }
    if ($ContextClaim) { $rules = @($rules) + @(@{ id = "AuthenticationContext_EndUser_Assignment"; isEnabled = $true; claimValue = $ContextClaim }) }
    if ($Approvers) { $rules = @($rules) + @(@{ id = "Approval_EndUser_Assignment"; setting = @{ isApprovalRequired = $true; approvalStages = @(@{ primaryApprovers = $Approvers }) } }) }
    @{ roleDefinitionId = $RoleId; policyId = "policy-$RoleId"; policy = @{ rules = $rules } }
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

    # EID-066: approval on every critical role, from each role's own policy.
    $secAdmin = "194ae4cb-b126-40b2-bd5b-6091b380977d"
    Test-Scenario EID-066 "Approval on all critical roles" Pass @{ 'roleManagementPolicyAssignments' = ConvertTo-Page @((New-PimPolicy $ga -ApprovalRequired $true), (New-PimPolicy $pra -ApprovalRequired $true), (New-PimPolicy $secAdmin -ApprovalRequired $true)) }
    Test-Scenario EID-066 "Security Administrator without approval" Fail @{ 'roleManagementPolicyAssignments' = ConvertTo-Page @((New-PimPolicy $ga -ApprovalRequired $true), (New-PimPolicy $pra -ApprovalRequired $true), (New-PimPolicy $secAdmin -ApprovalRequired $false)) } "role $secAdmin, policy policy-$secAdmin"
    Test-Scenario EID-066 "Approval rule missing" Fail @{ 'roleManagementPolicyAssignments' = ConvertTo-Page @(New-PimPolicy $ga) }

    # EID-068: critical roles 2 hours, other roles 6 hours, strict greater-than, missing or unreadable is not a pass.
    $other = "00000000-0000-0000-0000-0000000000aa"
    $defs = @{ 'roleManagement/directory/roleDefinitions' = ConvertTo-Page @(@{ id = $other; displayName = "Other admin role" }, @{ id = $ga; displayName = "Global Administrator" }) }
    $pim = { param($GaMax, $OtherMax) $d = $defs.Clone(); $d['roleManagementPolicyAssignments'] = ConvertTo-Page @((New-PimPolicy $ga -Max $GaMax), (New-PimPolicy $other -Max $OtherMax)); $d }
    Test-Scenario EID-068 "At the limits (2h and 6h)" Pass (& $pim "PT2H" "PT6H")
    Test-Scenario EID-068 "Critical role at 3 hours" Fail (& $pim "PT3H" "PT6H") "Global Administrator \(role $ga, policy policy-$ga\): PT3H is 3h, limit 2h"
    Test-Scenario EID-068 "Other role at 8 hours" Fail (& $pim "PT2H" "PT8H") "Other admin role .*limit 6h"
    Test-Scenario EID-068 "Critical role at 90 minutes" Pass (& $pim "PT1H30M" "PT1H")
    Test-Scenario EID-068 "Missing duration" Fail (& $pim $null "PT6H") "missing or unreadable"
    Test-Scenario EID-068 "Unreadable duration" Fail (& $pim "8 hours" "PT6H") "'8 hours' missing or unreadable"

    # Report-only note on a failed Conditional Access check.
    $roCa = ConvertTo-Page @(@{ id = "ca-ro"; displayName = "Register devices with MFA"; state = "enabledForReportingButNotEnforced"; conditions = @{ users = @{ includeUsers = @("All") }; applications = @{ includeUserActions = @("urn:user:registerdevice") } }; grantControls = @{ builtInControls = @("mfa") } })
    Test-Scenario EID-009 "Matching policy is report-only" Fail @{ 'conditionalAccess/policies' = $roCa } "Exists but report-only: Register devices with MFA \(ca-ro\)"
    Test-Scenario EID-001 "Role coverage only in report-only" Fail @{ 'conditionalAccess/policies' = ConvertTo-Page @(@{ id = "ca-ro2"; displayName = "Admins phishing-resistant"; state = "enabledForReportingButNotEnforced"; conditions = @{ users = @{ includeUsers = @("All") }; applications = @{ includeApplications = @("All") } }; grantControls = @{ authenticationStrength = @{ id = "00000000-0000-0000-0000-000000000004" } } }) } "Exists but report-only: Admins phishing-resistant"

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
    # Risk detections: EID-050 takes what EID-051 to EID-055 and EID-052 don't.
    $det = @{ 'riskDetections' = ConvertTo-Page @(@{ riskEventType = "anonymizedIPAddress"; userPrincipalName = "anon@contoso.example" }, @{ riskEventType = "unlikelyTravel"; userPrincipalName = "travel@contoso.example" }) }
    Test-Scenario EID-050 "Anonymous IP stays in EID-050" Fail $det "anon@"
    Test-Scenario EID-051 "Impossible travel" Fail $det "travel@"
    Test-Scenario EID-053 "No malware detections" Pass $det

    # EID-041 and EID-042: apps consented to by one user, or by several.
    $apps = @{ 'servicePrincipals\?\$select=id,appId' = ConvertTo-Page @(@{ id = "sp1"; appId = "a1"; displayName = "App One"; servicePrincipalType = "Application"; appOwnerOrganizationId = "00000000-0000-0000-0000-0000000000b1" }, @{ id = "sp2"; appId = "a2"; displayName = "App Two"; servicePrincipalType = "Application"; appOwnerOrganizationId = "00000000-0000-0000-0000-0000000000b1" })
        'oauth2PermissionGrants' = ConvertTo-Page @(@{ clientId = "sp1"; consentType = "Principal"; principalId = "u1"; scope = "User.Read" }, @{ clientId = "sp2"; consentType = "Principal"; principalId = "u1"; scope = "User.Read" }, @{ clientId = "sp2"; consentType = "Principal"; principalId = "u2"; scope = "User.Read" }) }
    Test-Scenario EID-041 "One consenting user" Review $apps "App One"
    Test-Scenario EID-042 "Several consenting users" Review $apps "App Two"

    # EID-118: an emergency account excluded through a group counts.
    $ea = "00000000-0000-0000-0000-0000000000e1"
    Test-Scenario EID-118 "Excluded through a group" Pass @{ 'conditionalAccess/policies' = New-CaPolicy -ExcludeGroup "g1"; 'groups/g1/transitiveMembers' = ConvertTo-Page @(@{ id = $ea }) } -Emergency $ea
    Test-Scenario EID-118 "Not in the excluded group" Review @{ 'conditionalAccess/policies' = New-CaPolicy -ExcludeGroup "g1"; 'groups/g1/transitiveMembers' = ConvertTo-Page @(@{ id = "someone-else" }) } -Emergency $ea

    # Conditional Access shapes.
    function New-Ca { param($Users = @("All"), $Roles = @(), $Apps = @("All"), $Grant = @("block"), $ClientApp = @("all"), $SignInRisk = @(), $ExcludeGroup = @(), $UserAction = @())
        ConvertTo-Page @(@{ id = "ca"; displayName = "Policy"; state = "enabled"; conditions = @{ users = @{ includeUsers = $Users; includeRoles = $Roles; excludeGroups = $ExcludeGroup }; applications = @{ includeApplications = $Apps; includeUserActions = $UserAction }; clientAppTypes = $ClientApp; signInRiskLevels = $SignInRisk }; grantControls = @{ builtInControls = $Grant } }) }
    Test-Scenario EID-119 "Block policy with no exclusion" Fail @{ 'conditionalAccess/policies' = New-Ca }
    Test-Scenario EID-119 "Block policy with an excluded group" Pass @{ 'conditionalAccess/policies' = New-Ca -ExcludeGroup @("g1") }
    Test-Scenario EID-177 "Legacy block for all users" Pass @{ 'conditionalAccess/policies' = New-Ca -ClientApp @("other", "exchangeActiveSync") }
    Test-Scenario EID-177 "Legacy block for Global Administrator only" Fail @{ 'conditionalAccess/policies' = New-Ca -Users @() -Roles @($ga) -ClientApp @("other") } "Privileged Role Administrator"
    Test-Scenario EID-183 "High risk only" Fail @{ 'conditionalAccess/policies' = New-Ca -Apps @() -UserAction @("urn:user:registersecurityinfo") -SignInRisk @("high") }
    Test-Scenario EID-183 "High and medium risk" Pass @{ 'conditionalAccess/policies' = New-Ca -Apps @() -UserAction @("urn:user:registersecurityinfo") -SignInRisk @("high", "medium") }
    Test-Scenario EID-209 "MFA only" Fail @{ 'conditionalAccess/policies' = New-Ca -Grant @("mfa") } "no compliant-device policy"
    Test-Scenario EID-209 "MFA and compliant device for all apps" Pass @{ 'conditionalAccess/policies' = ConvertTo-Json -Depth 12 -InputObject @{ value = @((New-Ca -Grant @("mfa") | ConvertFrom-Json).value[0], (New-Ca -Grant @("compliantDevice") | ConvertFrom-Json).value[0]) } }

    # EID-184: each critical-role user needs a license with the P2 plan left on.
    $p2 = @{ 'roleManagement/directory/roleAssignments' = ConvertTo-Page @(@{ roleDefinitionId = $ga; principalId = "u1"; principal = @{ '@odata.type' = "#microsoft.graph.user"; id = "u1" } })
        'subscribedSkus' = ConvertTo-Page @(@{ skuId = "sku-p2"; servicePlans = @(@{ servicePlanName = "AAD_PREMIUM_P2"; servicePlanId = "plan-p2" }) }) }
    $withP2 = $p2.Clone(); $withP2['imAddresses'] = ConvertTo-Page @(@{ id = "u1"; userPrincipalName = "admin@contoso.example"; assignedLicenses = @(@{ skuId = "sku-p2"; disabledPlans = @() }) })
    $planOff = $p2.Clone(); $planOff['imAddresses'] = ConvertTo-Page @(@{ id = "u1"; userPrincipalName = "admin@contoso.example"; assignedLicenses = @(@{ skuId = "sku-p2"; disabledPlans = @("plan-p2") }) })
    Test-Scenario EID-184 "Admin has P2" Pass $withP2
    Test-Scenario EID-184 "P2 plan turned off" Fail $planOff "admin@"
    # EID-205: cloud exclusion groups that are role-assignable.
    $exGroup = { param($Assignable) @{ 'conditionalAccess/policies' = New-CaPolicy -ExcludeGroup "g1"; 'groups\?\$select=id,displayName' = ConvertTo-Page @(@{ id = "g1"; displayName = "CA exclusions"; securityEnabled = $true; groupTypes = @(); isAssignableToRole = $Assignable }) } }
    Test-Scenario EID-205 "Role-assignable exclusion group" Review (& $exGroup $true) "CA exclusions"
    Test-Scenario EID-205 "Ordinary exclusion group" Pass (& $exGroup $false)

    # Issue 8 #3: a role excluded from an All users policy is not covered.
    $strong = @{ authenticationStrength = @{ id = "00000000-0000-0000-0000-000000000004" } }
    function New-AdminCa { param($ExcludeRoles = @()) ConvertTo-Page @(@{ id = "ca-adm"; displayName = "Admins phishing-resistant"; state = "enabled"; conditions = @{ users = @{ includeUsers = @("All"); excludeRoles = $ExcludeRoles }; applications = @{ includeApplications = @("All") } }; grantControls = $strong }) }
    Test-Scenario EID-001 "All users, no role excluded" Pass @{ 'conditionalAccess/policies' = New-AdminCa }
    Test-Scenario EID-001 "All users, Global Administrator excluded" Fail @{ 'conditionalAccess/policies' = New-AdminCa -ExcludeRoles @($ga) } "Global Administrator"
    # Issue 8 #8: Billing Administrator must be covered too (Microsoft's 14 recommended roles).
    $billing = "b0f54661-2d74-4c50-afa3-1ec803f12efe"
    $critical = @("62e90394-69f5-4237-9190-012177145e10", "e8611ab8-c189-46e8-94e1-60213ab1f814", "7be44c8a-adaf-4e2a-84d6-ab2649e08a13", "194ae4cb-b126-40b2-bd5b-6091b380977d", "9b895d92-2cd3-44c7-9d02-a6ac2d5ea5c3", "158c047a-c907-4556-b7ef-446551a6b5f7", "b1be1c3e-b65d-4f19-8427-f6fa0d97feb9", "29232cdf-9323-42fd-ade2-1d097af3e4de", "f28a1f50-f6e7-4571-818b-6a12f2af6b6c", "fe930be7-5e62-47db-91af-98c3a49a38b1", "8ac3fc64-6eca-42ea-9e69-59f4c7b60eb2", "c4e39bd9-1100-46d3-8c65-fb160da0071f", "966707d0-3269-4727-9be2-8c3a10f19b9d", "729827e3-9c14-49f7-bb1b-9608f156bbb8")
    $roleCa = { param($Roles) ConvertTo-Page @(@{ id = "ca-roles"; displayName = "Admins phishing-resistant"; state = "enabled"; conditions = @{ users = @{ includeUsers = @(); includeRoles = @($Roles) }; applications = @{ includeApplications = @("All") } }; grantControls = $strong }) }
    Test-Scenario EID-001 "Critical roles listed, Billing Administrator missing" Fail @{ 'conditionalAccess/policies' = & $roleCa $critical } "Billing Administrator"
    Test-Scenario EID-001 "All 15 admin roles listed" Pass @{ 'conditionalAccess/policies' = & $roleCa (@($critical) + $billing) }
    Test-Scenario EID-068 "Billing Administrator keeps the 6-hour limit" Pass @{ 'roleManagementPolicyAssignments' = ConvertTo-Page @(New-PimPolicy $billing -Max "PT6H") }

    # Issue 8 #6: guests excluded from an All users policy are not covered; a partial type list is Review.
    $allTypes = "internalGuest,b2bCollaborationGuest,b2bCollaborationMember,b2bDirectConnectUser,otherExternalUser,serviceProvider"
    function New-GuestCa { param($Users = @{ includeUsers = @("All") }) ConvertTo-Page @(@{ id = "ca-g"; displayName = "Guests MFA"; state = "enabled"; conditions = @{ users = $Users; applications = @{ includeApplications = @("All") } }; grantControls = @{ builtInControls = @("mfa") } }) }
    Test-Scenario XTAP-15 "All users, guests not excluded" Pass @{ 'conditionalAccess/policies' = New-GuestCa }
    Test-Scenario XTAP-15 "All users, every external type excluded" Fail @{ 'conditionalAccess/policies' = New-GuestCa @{ includeUsers = @("All"); excludeGuestsOrExternalUsers = @{ guestOrExternalUserTypes = $allTypes; externalTenants = @{ membershipKind = "all" } } } }
    Test-Scenario XTAP-15 "All users, GuestsOrExternalUsers excluded" Fail @{ 'conditionalAccess/policies' = New-GuestCa @{ includeUsers = @("All"); excludeUsers = @("GuestsOrExternalUsers") } }
    Test-Scenario XTAP-15 "B2B collaboration guests only" Review @{ 'conditionalAccess/policies' = New-GuestCa @{ includeGuestsOrExternalUsers = @{ guestOrExternalUserTypes = "b2bCollaborationGuest"; externalTenants = @{ membershipKind = "all" } } } } "covers b2bCollaborationGuest"
    Test-Scenario XTAP-15 "Both B2B collaboration types, all tenants" Pass @{ 'conditionalAccess/policies' = New-GuestCa @{ includeGuestsOrExternalUsers = @{ guestOrExternalUserTypes = "b2bCollaborationGuest,b2bCollaborationMember"; externalTenants = @{ membershipKind = "all" } } } }
    Test-Scenario XTAP-15 "Both types, some tenants only" Review @{ 'conditionalAccess/policies' = New-GuestCa @{ includeGuestsOrExternalUsers = @{ guestOrExternalUserTypes = "b2bCollaborationGuest,b2bCollaborationMember"; externalTenants = @{ membershipKind = "enumerated"; members = @("00000000-0000-0000-0000-0000000000c1") } } } } "some external tenants"

    # Issue 8 #4: the authentication context policy must reach eligible users.
    $ctxPim = ConvertTo-Page @(New-PimPolicy $ga -ContextClaim "c1")
    function New-CtxCa { param($Users) ConvertTo-Page @(@{ id = "ca-ctx"; displayName = "Context MFA"; state = "enabled"; conditions = @{ users = $Users; applications = @{ includeApplications = @(); includeAuthenticationContextClassReferences = @("c1") } }; grantControls = @{ builtInControls = @("mfa") } }) }
    $eligibleGa = ConvertTo-Page @(@{ roleDefinitionId = $ga; principalId = "u-elig"; principal = @{ '@odata.type' = "#microsoft.graph.user"; id = "u-elig" } })
    Test-Scenario EID-065 "Context policy targets roles only" Fail @{ 'roleManagementPolicyAssignments' = $ctxPim; 'conditionalAccess/policies' = New-CtxCa @{ includeRoles = @($ga) } } "directory roles only"
    Test-Scenario EID-065 "Context policy excludes a group with an eligible user" Fail @{ 'roleManagementPolicyAssignments' = $ctxPim; 'conditionalAccess/policies' = New-CtxCa @{ includeUsers = @("All"); excludeGroups = @("g-ex") }; 'roleEligibilityScheduleInstances' = $eligibleGa; 'groups/g-ex/transitiveMembers' = ConvertTo-Page @(@{ id = "u-elig" }) } "excludes an eligible user"
    Test-Scenario EID-065 "Context policy excludes someone not eligible" Pass @{ 'roleManagementPolicyAssignments' = $ctxPim; 'conditionalAccess/policies' = New-CtxCa @{ includeUsers = @("All"); excludeUsers = @("u-other") }; 'roleEligibilityScheduleInstances' = $eligibleGa }

    # Issue 8 #5: XTAP-29 judges the default tenant restrictions the same way XTAP-31 does.
    Test-Scenario XTAP-29 "Default blocks all apps" Review @{ 'crossTenantAccessPolicy/default' = ConvertTo-Json -Depth 8 @{ tenantRestrictions = New-Tr blocked blocked $allApps } } "Enforcement not verified"
    Test-Scenario XTAP-29 "Default allows all" Fail @{ 'crossTenantAccessPolicy/default' = ConvertTo-Json -Depth 8 @{ tenantRestrictions = New-Tr allowed allowed $allApps } }
    Test-Scenario XTAP-29 "Default blocks only listed apps" Fail @{ 'crossTenantAccessPolicy/default' = ConvertTo-Json -Depth 8 @{ tenantRestrictions = New-Tr blocked blocked $someApps } }
    Test-Scenario XTAP-29 "Default allows only listed apps" Review @{ 'crossTenantAccessPolicy/default' = ConvertTo-Json -Depth 8 @{ tenantRestrictions = New-Tr allowed allowed $someApps } }
)
"scenarios=$($results.Count)"
$results | Select-Object Check, Scenario, Expected, Actual, Result | Format-Table -AutoSize | Out-String -Width 200 | Write-Output
$results | Where-Object Result -eq "FAIL" | ForEach-Object { "FAILED $($_.Check) '$($_.Scenario)': $($_.Evidence)" }
"passed=$(@($results | Where-Object Result -eq 'PASS').Count) failed=$(@($results | Where-Object Result -eq 'FAIL').Count)"
Remove-Item $root -Recurse -Force
