# Starts MariaDB (if needed) and all rAthena server processes for LAN play.
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\config.ps1"

Ensure-MariaDB
$ip = Get-LanIPv4
Apply-LanIp -Ip $ip | Out-Null

$exes = @(
    'login-server.exe',
    'char-server.exe',
    'map-server.exe',
    'web-server.exe'
)

foreach ($exe in $exes) {
    $name = [IO.Path]::GetFileNameWithoutExtension($exe)
    Get-Process -Name $name -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
}

Start-Sleep -Milliseconds 500

foreach ($exe in $exes) {
    $path = Join-Path $ServerDir $exe
    if (-not (Test-Path $path)) { throw "Missing $path - rebuild the server first." }
    Start-Process -FilePath $path -WorkingDirectory $ServerDir
    Start-Sleep -Milliseconds 800
}

Write-Host ''
Write-Host 'RO Offline server is starting.' -ForegroundColor Green
Write-Host "LAN address for players: $ip" -ForegroundColor Cyan
Write-Host 'Ports: login 6900 | char 6121 | map 5121 | web 8888'
Write-Host ''
Write-Host 'Default GM account: admin / admin1'
Write-Host 'Or register in-client with: yourname_M  /  password'
Write-Host ''
Write-Host 'Share the client folder (with clientinfo.xml pointing to this IP) with LAN players.'
