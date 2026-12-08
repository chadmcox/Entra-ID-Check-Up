$script:moduleRoot = $PSScriptRoot
Get-ChildItem -Path (Join-Path $PSScriptRoot "Private"), (Join-Path $PSScriptRoot "Public") -Filter "*.ps1" |
    Sort-Object FullName | ForEach-Object { . $_.FullName }
Export-ModuleMember -Function Invoke-EntraIDCheckup, Get-EntraIDCheck
