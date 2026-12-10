<#PSScriptInfo
.VERSION 2026.12
.GUID df26b020-96ba-4b8d-a5db-648058890130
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
User, application and consent helper functions.
url: Microsoft Graph authentication commands - https://learn.microsoft.com/powershell/microsoftgraph/authentication-commands
#>
# Users, groups, devices, applications and consent.
$script:microsoftTenants = "f8cdef31-a31e-4b4a-93e4-5f571e91255a", "72f988bf-86f1-41af-91ab-2d7cd011db47"
$script:graphAppId = "00000003-0000-0000-c000-000000000000"
$script:personalMail = "(gmail|outlook|hotmail|yahoo|live|icloud|aol|proton)\."
function Get-ThirdPartySp { Get-Data sps | Where-Object { $_.appOwnerOrganizationId -notin $script:microsoftTenants -and $_.servicePrincipalType -eq "Application" } }
function Get-AppCredential { param($Object) @($Object.passwordCredentials) + @($Object.keyCredentials) | Where-Object { $null -ne $_ } }
function Get-Grant {
    param([string]$Scope, [string]$ConsentType)
    $ids = @(Get-ThirdPartySp).id
    Get-Data grants | Where-Object { $_.clientId -in $ids -and (-not $Scope -or $_.scope -match $Scope) -and (-not $ConsentType -or $_.consentType -eq $ConsentType) }
}
function Get-SpName { param($Ids) Get-Data sps | Where-Object { $_.id -in $Ids } }
# Application permissions granted on a resource (Microsoft Graph by default), by permission name.
function Get-GraphAppRole {
    param([string]$Permission, [string]$ResourceAppId = $script:graphAppId)
    if (-not $script:resourceSp.ContainsKey($ResourceAppId)) {
        $sp = try { Invoke-GraphPage "servicePrincipals(appId='$ResourceAppId')?`$select=id,appRoles" } catch { $null }   # not every tenant has every resource
        $script:resourceSp[$ResourceAppId] = $sp
        $script:resourceAssigned[$ResourceAppId] = if ($sp) { @(Get-GraphItem "servicePrincipals/$($sp.id)/appRoleAssignedTo?`$top=999") } else { @() }
    }
    $ids = @($script:resourceSp[$ResourceAppId].appRoles | Where-Object { $_.value -match $Permission }).id
    $script:resourceAssigned[$ResourceAppId] | Where-Object { $_.appRoleId -in $ids }
}
# Apps holding a Graph permission, their owners, and users in roles that can do the same thing.
function Get-PathHolder {
    param([string]$Permission, [string[]]$RoleId)
    $sp = @(Get-SpName (Get-GraphAppRole $Permission).principalId)
    @($sp) + @($sp | ForEach-Object {
        $app = $_
        Get-GraphItem "servicePrincipals/$($app.id)/owners?`$select=id,displayName,userPrincipalName" | ForEach-Object { "owner of $($app.displayName): $(if ($_.userPrincipalName) { $_.userPrincipalName } else { $_.displayName })" }
    }) + @(Get-RoleUser $RoleId | ForEach-Object { "role member: $($_.userPrincipalName)" })
}
function Get-MemberUser { Get-Data usersbasic | Where-Object { $_.userType -eq "Member" } }
function Get-SignInUser { Get-Data users }   # signInActivity needs Entra ID P1; without it these checks report Error
