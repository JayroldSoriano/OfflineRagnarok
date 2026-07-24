# Detects current LAN IP and rewrites server + client connection files.
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\config.ps1"
$ip = Get-LanIPv4
Apply-LanIp -Ip $ip | Out-Null
Write-Host "Applied LAN IP: $ip" -ForegroundColor Green
Write-Host "Updated: server\conf\import\char_conf.txt, map_conf.txt, subnet_athena.conf, client\clientinfo.xml, client\data\clientinfo.xml, client\data\sclientinfo.xml"
