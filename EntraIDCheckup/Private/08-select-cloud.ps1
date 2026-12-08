function Select-Cloud {
    if ($Environment) { return $Environment }
    Get-MgEnvironment | Where-Object Name -in "Global", "USGov", "USGovDoD" |
        Format-Table Name, GraphEndpoint | Out-Host
    $answer = Read-Host "Cloud name (Enter = Global; GCC uses Global)"
    if ($answer) { $answer } else { "Global" }
}
