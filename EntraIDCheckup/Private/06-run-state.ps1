# Write to a temporary file, then rename, so a reboot never leaves half a file in place.
function Save-Json {
    param($Value, [string]$Path)
    ConvertTo-Json -InputObject $Value -Depth 30 -Compress | Set-Content -Path "$Path.tmp" -Encoding UTF8
    Move-Item -Path "$Path.tmp" -Destination $Path -Force
}
