param(
    [Parameter(Mandatory = $true)][string]$Username,
    [Parameter(Mandatory = $true)][string]$Password,
    [ValidateSet('M','F')][string]$Sex = 'M',
    [int]$GroupId = 0
)

$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\config.ps1"
Ensure-MariaDB

$mysql = Get-MysqlExe
$sql = "INSERT INTO login (userid, user_pass, sex, email, group_id) VALUES ('$Username', '$Password', '$Sex', 'player@local', $GroupId);"
$output = & $mysql -u $DbUser "-p$DbPass" $DbName -e $sql 2>&1
if ($LASTEXITCODE -ne 0) {
    throw "Failed to create account. MySQL said: $output"
}

Write-Host "Created account '$Username' / '$Password' (group $GroupId, sex $Sex)" -ForegroundColor Green
if ($GroupId -ge 99) {
    Write-Host 'GM tip: in-game type @commands after logging in.' -ForegroundColor Cyan
}
