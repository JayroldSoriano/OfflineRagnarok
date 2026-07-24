# Stops rAthena server processes (leaves MariaDB running by default).
$ErrorActionPreference = 'Continue'
$names = @('login-server','char-server','map-server','web-server')
foreach ($n in $names) {
    Get-Process -Name $n -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
}
Write-Host 'rAthena server processes stopped.' -ForegroundColor Yellow

if ($args -contains '-Database' -or $args -contains '-All') {
    Get-Process -Name 'mysqld','mariadbd' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Write-Host 'MariaDB stopped.' -ForegroundColor Yellow
}
