<#PSScriptInfo
.VERSION 2026.12
.GUID b19b8cc0-1b6a-4a7c-8dce-3d3cd94a3efd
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
Cached, paged Graph reads and result helpers.
url: Microsoft Graph permissions reference - https://learn.microsoft.com/graph/permissions-reference
#>
# Data access (cached, paged) and result helpers.
# Relative to the cloud chosen at Connect-MgGraph -Environment. Never put a host name here.
$script:base = $null      # "<GraphEndpoint>/beta", set after the cloud is chosen
$script:cache = @{}
$script:failure = @{}
$script:resourceSp = @{}
$script:resourceAssigned = @{}
$script:groupUsers = @{}
$script:roleName = $null

function Invoke-GraphPage {
    param([string]$Uri)
    if ($Uri -notlike "https://*") { $Uri = "$script:base/$Uri" }
    foreach ($attempt in 1..5) {
        try { return Invoke-MgGraphRequest -Method GET -Uri $Uri -OutputType PSObject -Headers @{ ConsistencyLevel = "eventual" } }
        catch {
            $message = $_.Exception.Message
            if ($attempt -eq 5 -or $message -notmatch "429|TooManyRequests|502|503|504|BadGateway|ServiceUnavailable|GatewayTimeout|timed out|canceled") { throw "Graph read failed: $Uri : $message" }
            Start-Sleep -Seconds (15 * $attempt)
        }
    }
}

# Live read of every page. Used for small per-object lookups inside a check.
# GET many URLs through Graph $batch, 20 per request, instead of one call each. Returns each response (id = the URL's index, status, body).
# Throttled items (429) are retried; any still throttled after 5 tries are returned as 429.
function Invoke-GraphBatch {
    param([string[]]$Uri)
    for ($start = 0; $start -lt $Uri.Count; $start += 20) {
        $pending = @($start..([math]::Min($start + 19, $Uri.Count - 1)))
        foreach ($attempt in 1..5) {
            $body = @{ requests = @($pending | ForEach-Object { @{ id = "$_"; method = "GET"; url = "/$($Uri[$_])" } }) } | ConvertTo-Json -Depth 5
            $response = @((Invoke-MgGraphRequest -Method POST -Uri "$script:base/`$batch" -Body $body -ContentType "application/json" -OutputType PSObject).responses)
            $response | Where-Object { $_.status -ne 429 -or $attempt -eq 5 }
            $pending = @($response | Where-Object { $_.status -eq 429 } | ForEach-Object { [int]$_.id })
            if (-not $pending.Count -or $attempt -eq 5) { break }
            Start-Sleep -Seconds (15 * $attempt)
        }
    }
}
function Get-GraphItem {
    param([string]$Uri)
    do {
        $page = Invoke-GraphPage $Uri
        if ($page.PSObject.Properties.Name -contains "value") { $page.value } else { $page }
        $Uri = $page.'@odata.nextLink'
    } while ($Uri)
}

# Large datasets: one file per page. The last saved page holds the nextLink to resume from.
function Save-Dataset {
    param([string]$Name, [switch]$Restarted)
    $folder = (New-Item -ItemType Directory -Path (Join-Path $dataPath $Name) -Force).FullName
    $files = @(Get-ChildItem -Path $folder -Filter "*.json" | Sort-Object Name)
    $number = $files.Count
    $uri = if ($number) { (Get-Content -Path $files[-1].FullName -Raw | ConvertFrom-Json).'@odata.nextLink' } else { $script:sources[$Name] }
    $resumed = $number -gt 0
    while ($uri) {
        try { $page = Invoke-GraphPage $uri }
        catch {
            # A saved nextLink can expire. Start this dataset again, once.
            if (-not $resumed -or $Restarted) { throw }
            Remove-Item -Path (Join-Path $folder "*") -Force
            Save-Dataset -Name $Name -Restarted
            return
        }
        $number++
        Save-Json -Value $page -Path (Join-Path $folder ("page-{0:d6}.json" -f $number))
        $uri = $page.'@odata.nextLink'
    }
}

$script:sources = @{
    ca           = "identity/conditionalAccess/policies"
    locations    = "identity/conditionalAccess/namedLocations"
    authz        = "policies/authorizationPolicy"
    methods      = "policies/authenticationMethodsPolicy"
    secdefaults  = "policies/identitySecurityDefaultsEnforcementPolicy"
    adminconsent = "policies/adminConsentRequestPolicy"
    appmgmt      = "policies/defaultAppManagementPolicy"
    devicepolicy = "policies/deviceRegistrationPolicy"
    selfsignup   = "policies/authenticationFlowsPolicy"
    claims       = "policies/claimsMappingPolicies"
    hrd          = "policies/homeRealmDiscoveryPolicies"
    settings     = "settings"
    org          = "organization"
    domains      = "domains"
    skus         = "subscribedSkus"
    lifecycle    = "groupLifecyclePolicies"
    users        = "users?`$select=id,displayName,userPrincipalName,userType,accountEnabled,onPremisesSyncEnabled,lastPasswordChangeDateTime,usageLocation,externalUserState,createdDateTime,otherMails,mail,assignedLicenses,identities,signInActivity&`$top=500"
    usersbasic   = "users?`$select=id,displayName,userPrincipalName,userType,accountEnabled,onPremisesSyncEnabled,lastPasswordChangeDateTime,usageLocation,externalUserState,createdDateTime,otherMails,mail,imAddresses,assignedPlans,assignedLicenses,licenseAssignmentStates,identities&`$top=999"
    registration = "reports/authenticationMethods/userRegistrationDetails"
    groups       = "groups?`$select=id,displayName,securityEnabled,mailEnabled,groupTypes,onPremisesSyncEnabled,isAssignableToRole,isManagementRestricted,membershipRule,membershipRuleProcessingState,assignedLicenses&`$top=999"
    groupowners  = "groups?`$select=id&`$expand=owners(`$select=id)&`$top=999"
    groupmembers = "groups?`$select=id&`$expand=members(`$select=id)&`$top=999"
    devices      = "devices?`$select=id,displayName,accountEnabled,approximateLastSignInDateTime,trustType,isCompliant,isManaged,operatingSystem&`$top=999"
    apps         = "applications?`$select=id,appId,displayName,passwordCredentials,keyCredentials,web,spa,publicClient,requiredResourceAccess&`$top=999"
    appowners    = "applications?`$select=id,appId,displayName&`$expand=owners(`$select=id)&`$top=999"
    appfic       = "applications?`$select=id,displayName&`$expand=federatedIdentityCredentials&`$top=999"
    sps          = "servicePrincipals?`$select=id,appId,displayName,servicePrincipalType,appOwnerOrganizationId,passwordCredentials,keyCredentials,replyUrls,appRoleAssignmentRequired,accountEnabled,tags,preferredSingleSignOnMode&`$top=999"
    grants       = "oauth2PermissionGrants?`$top=999"
    assignments  = "roleManagement/directory/roleAssignments?`$expand=principal"
    eligible     = "roleManagement/directory/roleEligibilityScheduleInstances?`$expand=principal"
    active       = "roleManagement/directory/roleAssignmentScheduleInstances?`$expand=principal"
    pim          = "policies/roleManagementPolicyAssignments?`$filter=scopeId eq '/' and scopeType eq 'DirectoryRole'&`$expand=policy(`$expand=rules)"
    reviews      = "identityGovernance/accessReviews/definitions"
    alertconfigs = "identityGovernance/roleManagementAlerts/alertConfigurations?`$filter=scopeId eq '/' and scopeType eq 'DirectoryRole'"
    roledefs     = "roleManagement/directory/roleDefinitions?`$select=id,displayName"
    riskyusers   = "identityProtection/riskyUsers?`$filter=riskState eq 'atRisk'"
    detections   = "identityProtection/riskDetections?`$filter=riskState eq 'atRisk'"
    riskysps     = "identityProtection/riskyServicePrincipals?`$filter=riskState eq 'atRisk'"
    recommend    = "directory/recommendations"
    onpremsync   = "directory/onPremisesSynchronization"
    xtap         = "policies/crossTenantAccessPolicy"
    xtapdefault  = "policies/crossTenantAccessPolicy/default"
    xtappartners = "policies/crossTenantAccessPolicy/partners"
    xtapsync     = "policies/crossTenantAccessPolicy/partners?`$select=tenantId&`$expand=identitySynchronization"
    mto          = "tenantRelationships/multiTenantOrganization/tenants"
    blueprints   = "applications/microsoft.graph.agentIdentityBlueprint"
    bpprincipals = "servicePrincipals/microsoft.graph.agentIdentityBlueprintPrincipal"
    agents       = "servicePrincipals/microsoft.graph.agentIdentity"
    agentusers   = "users/microsoft.graph.agentUser"
}

function Get-Data {
    param([string]$Name)
    if ($script:failure.ContainsKey($Name)) { throw $script:failure[$Name] }
    if (-not $script:cache.ContainsKey($Name)) {
        try {
            Save-Dataset -Name $Name
            $script:cache[$Name] = @(Get-ChildItem -Path (Join-Path $dataPath $Name) -Filter "*.json" | Sort-Object Name | ForEach-Object {
                $page = Get-Content -Path $_.FullName -Raw | ConvertFrom-Json
                if ($page.PSObject.Properties.Name -contains "value") { $page.value } else { $page }
            })
        }
        catch { $script:failure[$Name] = $_.Exception.Message; throw }
    }
    # These always hold something in a real tenant. Empty means we cannot judge, so never Pass.
    if ($Name -in "org", "authz", "methods", "domains", "skus", "users", "usersbasic", "registration", "assignments", "pim" -and -not $script:cache[$Name].Count) {
        throw "Dataset '$Name' returned no data. Check permissions and licensing."
    }
    $script:cache[$Name]
}

function New-Result {
    param($Status, $Evidence)
    $Status | Select-Object @{ n = "Status"; e = { $_ } }, @{ n = "Evidence"; e = { $Evidence } }
}
function Test-Pass { param([bool]$Condition, $Evidence) New-Result $(if ($Condition) { "Pass" } else { "Fail" }) $Evidence }
function Format-Item {
    param([object[]]$Item)
    $names = $Item | Select-Object -First 15 | ForEach-Object {
        if ($_ -is [string]) { $_ } elseif ($_.userPrincipalName) { $_.userPrincipalName } elseif ($_.displayName -and $_.id) { "$($_.displayName) ($($_.id)$(if ($_.appId) { ", appId $($_.appId)" }))" } elseif ($_.displayName) { $_.displayName } else { $_.id }
    }
    "$($Item.Count): $($names -join '; ')"
}
# Any item found = Fail (or Review). Nothing found = Pass.
function Test-None {
    param([object[]]$Item, [string]$Found = "Fail")
    $Item = @($Item | Where-Object { $null -ne $_ })
    if ($Item.Count) { New-Result $Found (Format-Item $Item) } else { New-Result "Pass" "None found." }
}
function Test-Old { param($Date, [int]$Days) (-not $Date) -or ([datetime]$Date -lt (Get-Date).AddDays(-$Days)) }
