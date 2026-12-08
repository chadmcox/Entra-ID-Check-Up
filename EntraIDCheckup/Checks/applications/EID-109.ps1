# EID-109: SaaS applications use gallery integrations
# Run this file directly to execute only this check. The module dot-sources it instead.
if ($MyInvocation.InvocationName -ne ".") { Import-Module (Join-Path $PSScriptRoot "../../EntraIDCheckup.psd1"); Invoke-EntraIDCheckup -CheckId "EID-109" @args; return }
$script:checks["EID-109"] = { New-Result "Review" "$(@(Get-ThirdPartySp | Where-Object { $_.preferredSingleSignOnMode -and $_.tags -match 'CustomAppSingleSignOn|NonGallery' }).Count) non-gallery single sign-on apps." }
