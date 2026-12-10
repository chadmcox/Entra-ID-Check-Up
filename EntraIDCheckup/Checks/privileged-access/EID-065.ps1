<#PSScriptInfo
.VERSION 2026.12
.GUID c7a20331-b235-4aac-8af3-ef34ac0e3bb9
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
Require MFA to activate admin roles.
url: https://learn.microsoft.com/entra/id-governance/privileged-identity-management/pim-how-to-change-default-settings
#>
<#
.SYNOPSIS
Require MFA to activate admin roles (EID-065)
.DESCRIPTION
Activation is the moment to prove it's really the admin. This checks every role whose name ends in Administrator.
.NOTES
Module: Microsoft.Graph.Authentication
Graph scopes: RoleManagementPolicy.Read.Directory RoleManagement.Read.Directory Policy.Read.All; plus Organization.Read.All to identify the tenant
Entra role: Global Reader (not verified for every call)
Run this file directly to run only this check. The module dot-sources it instead.
.EXAMPLE
.\EID-065.ps1 -Environment Global
#>
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-065" @args; return }
$script:checks["EID-065"] = {
    # Per role: MFA on activation, or an authentication context that an enabled Conditional Access policy enforces with MFA.
    # PIM falls back to MFA only when no Conditional Access policy targets the context; a disabled or report-only policy turns the fallback off.
    $name = Get-RoleName
    $roleId = @(@($script:criticalRoles.Keys) + @($name.Keys | Where-Object { $name[$_] -match "Administrator$" }) | Sort-Object -Unique)
    $noMfa = @(Get-PimRule "Enablement_EndUser_Assignment" $roleId | Where-Object { $_.rule.enabledRules -notcontains "MultiFactorAuthentication" })
    $context = @(Get-PimRule "AuthenticationContext_EndUser_Assignment" $roleId | Where-Object { $_.rule.isEnabled -and $_.rule.claimValue })
    $gap = @($noMfa | Where-Object {
        $role = $_.roleDefinitionId
        $claim = ($context | Where-Object { $_.roleDefinitionId -eq $role }).rule.claimValue
        if (-not $claim) { return $true }
        $target = @(Get-Data ca | Where-Object { $_.conditions.applications.includeAuthenticationContextClassReferences -contains $claim })
        $target.Count -and -not ($target | Where-Object { $_.state -eq "enabled" -and (Test-Mfa $_) })
    })
    Test-None $gap
}
