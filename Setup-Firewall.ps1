# Opens Windows Firewall for RO ports so LAN players can connect.
# Run this once as Administrator.
$ErrorActionPreference = 'Stop'

$rule = 'RO Offline LAN'
$ports = '6900,6121,5121,8888'

Get-NetFirewallRule -DisplayName $rule -ErrorAction SilentlyContinue | Remove-NetFirewallRule

New-NetFirewallRule -DisplayName $rule `
    -Direction Inbound `
    -Action Allow `
    -Protocol TCP `
    -LocalPort 6900,6121,5121,8888 `
    -Profile Private,Domain |
    Out-Null

Write-Host "Firewall rule '$rule' added for TCP $ports (Private/Domain profiles)." -ForegroundColor Green
Write-Host 'Friends on your Wi-Fi/LAN can now reach the server.'
