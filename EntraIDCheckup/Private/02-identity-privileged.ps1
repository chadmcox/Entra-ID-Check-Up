<#PSScriptInfo
.VERSION 2026.12
.GUID 67d7ea51-2802-4450-ab5d-adf787589617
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
Role, registration and settings helper functions.
url: Microsoft Graph authentication commands - https://learn.microsoft.com/powershell/microsoftgraph/authentication-commands
#>
$script:globalAdmin = "62e90394-69f5-4237-9190-012177145e10"
$script:criticalRoles = [ordered]@{
    "62e90394-69f5-4237-9190-012177145e10" = "Global Administrator"
    "e8611ab8-c189-46e8-94e1-60213ab1f814" = "Privileged Role Administrator"
    "7be44c8a-adaf-4e2a-84d6-ab2649e08a13" = "Privileged Authentication Administrator"
    "194ae4cb-b126-40b2-bd5b-6091b380977d" = "Security Administrator"
    "9b895d92-2cd3-44c7-9d02-a6ac2d5ea5c3" = "Application Administrator"
    "158c047a-c907-4556-b7ef-446551a6b5f7" = "Cloud Application Administrator"
    "b1be1c3e-b65d-4f19-8427-f6fa0d97feb9" = "Conditional Access Administrator"
    "29232cdf-9323-42fd-ade2-1d097af3e4de" = "Exchange Administrator"
    "f28a1f50-f6e7-4571-818b-6a12f2af6b6c" = "SharePoint Administrator"
    "fe930be7-5e62-47db-91af-98c3a49a38b1" = "User Administrator"
    "8ac3fc64-6eca-42ea-9e69-59f4c7b60eb2" = "Hybrid Identity Administrator"
    "c4e39bd9-1100-46d3-8c65-fb160da0071f" = "Authentication Administrator"
    "966707d0-3269-4727-9be2-8c3a10f19b9d" = "Password Administrator"
    "729827e3-9c14-49f7-bb1b-9608f156bbb8" = "Helpdesk Administrator"
}
# Roles that Conditional Access checks (Test-RoleCoverage) expect to be covered: the critical roles plus Billing Administrator,
# so the list matches Microsoft's 14 recommended roles (plus Hybrid Identity Administrator). Kept apart from $script:criticalRoles
# so PIM checks (approval, activation length) don't change. https://learn.microsoft.com/entra/identity/conditional-access/policy-admin-phish-resistant-mfa
$script:caAdminRoles = [ordered]@{}
$script:criticalRoles.GetEnumerator() | ForEach-Object { $script:caAdminRoles[$_.Key] = $_.Value }
$script:caAdminRoles["b0f54661-2d74-4c50-afa3-1ec803f12efe"] = "Billing Administrator"
# Active and eligible directory role assignments with their principals.
function Get-RoleMember {
    param([string[]]$RoleId = @($script:criticalRoles.Keys))
    @(Get-Data assignments) + @(Get-Data eligible) | Where-Object { $_.roleDefinitionId -in $RoleId }
}
function Get-RoleUser {
    param([string[]]$RoleId = @($script:criticalRoles.Keys))
    $ids = (Get-RoleMember $RoleId | Where-Object { $_.principal.'@odata.type' -match "user$" }).principalId | Sort-Object -Unique
    $direct = @(Get-Data usersbasic | Where-Object { $_.id -in $ids })
    $groupIds = (Get-RoleMember $RoleId | Where-Object { $_.principal.'@odata.type' -match "group$" }).principalId | Sort-Object -Unique
    $nested = @($groupIds | ForEach-Object { Get-GraphItem "groups/$_/transitiveMembers/microsoft.graph.user?`$select=id" }).id
    @($direct) + @(Get-Data usersbasic | Where-Object { $_.id -in $nested }) | Sort-Object id -Unique
}
# Role display names by role definition ID, read once.
function Get-RoleName {
    if (-not $script:roleName) { $script:roleName = @{}; Get-Data roledefs | ForEach-Object { $script:roleName[$_.id] = $_.displayName } }
    $script:roleName
}
# User IDs in a group, nested groups included. Cached, because several checks expand the same groups.
function Get-GroupUserId {
    param($GroupId)
    if (-not $script:groupUsers.ContainsKey($GroupId)) { $script:groupUsers[$GroupId] = @((Get-GraphItem "groups/$GroupId/transitiveMembers/microsoft.graph.user?`$select=id").id) }
    $script:groupUsers[$GroupId]
}
function Get-Registration { param($Ids) Get-Data registration | Where-Object { $_.id -in $Ids } }
function Get-Method { param($Id) (Get-Data methods).authenticationMethodConfigurations | Where-Object { $_.id -eq $Id } }
function Get-DefaultPermission { (Get-Data authz | Select-Object -First 1).defaultUserRolePermissions }
function Get-Setting {
    param($Template, $Name)
    ((Get-Data settings | Where-Object { $_.displayName -eq $Template }).values | Where-Object { $_.name -eq $Name }).value
}
function Get-PimRule {
    param($RuleId, [string[]]$RoleId = @($script:criticalRoles.Keys))
    Get-Data pim | Where-Object { $_.roleDefinitionId -in $RoleId } |
        Select-Object @{ n = "displayName"; e = { if ($script:criticalRoles.Contains($_.roleDefinitionId)) { $script:criticalRoles[$_.roleDefinitionId] } else { (Get-RoleName)[$_.roleDefinitionId] } } }, roleDefinitionId, policyId,
                      @{ n = "rule"; e = { $_.policy.rules | Where-Object { $_.id -eq $RuleId } } }
}
function Get-ApproverCount {
    param($Approver)
    # Distinct users who can approve: single users plus the direct user members of approver groups.
    # Service principals and nested groups can't approve, and a user listed twice is one approver.
    # The groupmembers dataset returns up to 20 members per group, enough to tell if there are two.
    $group = @(Get-Data groupmembers)
    @($Approver | ForEach-Object {
        $id = $_.groupId
        if ($_.userId) { $_.userId }
        elseif ($id) { ($group | Where-Object { $_.id -eq $id }).members | Where-Object { -not $_.'@odata.type' -or $_.'@odata.type' -match "user$" } | ForEach-Object { $_.id } }
    } | Sort-Object -Unique).Count
}
function Test-License { param($Plan) [bool](Get-Data skus | ForEach-Object { $_.servicePlans } | Where-Object { $_.servicePlanName -match $Plan }) }
