# Shared config for RO Offline scripts
$ErrorActionPreference = 'Stop'

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$ServerDir = Join-Path $Root 'server'
$ClientDir = Join-Path $Root 'client'
$MariaBin = 'C:\Program Files\MariaDB 12.3\bin'
$MariaData = 'C:\Program Files\MariaDB 12.3\data'
$MariaIni = Join-Path $Root 'mariadb-my.ini'
$DbUser = 'ragnarok'
$DbPass = 'ragnarok'
$DbName = 'ragnarok'
$DbLog = 'ragnarok_log'

function Get-LanIPv4 {
    $candidates = Get-NetIPAddress -AddressFamily IPv4 |
        Where-Object {
            $_.IPAddress -notlike '127.*' -and
            $_.IPAddress -notlike '169.254.*' -and
            $_.PrefixOrigin -ne 'WellKnown' -and
            $_.InterfaceAlias -notmatch 'vEthernet|WSL|Loopback|Virtual|Hyper-V|Default Switch'
        } |
        Sort-Object -Property InterfaceMetric

    if (-not $candidates) {
        $candidates = Get-NetIPAddress -AddressFamily IPv4 |
            Where-Object { $_.IPAddress -like '192.168.*' -or $_.IPAddress -like '10.*' }
    }

    if (-not $candidates) {
        throw 'Could not detect a LAN IPv4 address. Connect to Wi-Fi/Ethernet and retry.'
    }

    return $candidates[0].IPAddress
}

function Get-MysqlExe {
    $exe = Join-Path $MariaBin 'mysql.exe'
    if (-not (Test-Path $exe)) { throw "mysql.exe not found at $exe" }
    return $exe
}

function Ensure-MariaDB {
    $mysqld = Join-Path $MariaBin 'mysqld.exe'
    $running = Get-Process -Name 'mysqld','mariadbd' -ErrorAction SilentlyContinue
    if ($running) { return }

    if (-not (Test-Path $MariaIni)) {
        @"
[mysqld]
basedir=C:/Program Files/MariaDB 12.3
datadir=C:/Program Files/MariaDB 12.3/data
port=3306
innodb_buffer_pool_size=256M
character-set-server=utf8mb4
[client]
port=3306
"@ | Set-Content -Path $MariaIni -Encoding ASCII
    }

    Start-Process -FilePath $mysqld -ArgumentList "--defaults-file=$MariaIni" -WindowStyle Hidden
    $ok = $false
    for ($i = 0; $i -lt 20; $i++) {
        Start-Sleep -Seconds 1
        try {
            & (Get-MysqlExe) -u $DbUser -p$DbPass -e "SELECT 1;" 2>$null | Out-Null
            if ($LASTEXITCODE -eq 0) { $ok = $true; break }
        } catch {}
    }
    if (-not $ok) { throw 'MariaDB started but is not accepting connections yet.' }
}

function Apply-LanIp {
    param([string]$Ip)

    $char = Join-Path $ServerDir 'conf\import\char_conf.txt'
    $map = Join-Path $ServerDir 'conf\import\map_conf.txt'
    $subnet = Join-Path $ServerDir 'conf\subnet_athena.conf'

    @"
// LAN private server overrides (char)
server_name: RO Offline
login_ip: 127.0.0.1
char_ip: $Ip
char_new: yes
max_connect_user: -1
"@ | Set-Content -Path $char -Encoding ASCII

    @"
// LAN private server overrides (map)
char_ip: 127.0.0.1
map_ip: $Ip
"@ | Set-Content -Path $map -Encoding ASCII

    @"
// Subnet support file
// Format is:
// subnet: net-submask:char_ip:map_ip

subnet: 255.0.0.0:127.0.0.1:127.0.0.1
subnet: 255.255.255.0:${Ip}:${Ip}
"@ | Set-Content -Path $subnet -Encoding ASCII

    $clientInfo = Join-Path $ClientDir 'clientinfo.xml'
    if (Test-Path (Split-Path $clientInfo)) {
        @"
<?xml version="1.0" encoding="euc-kr" ?>
<clientinfo>
	<desc>RO Offline LAN</desc>
	<servicetype>korea</servicetype>
	<servertype>primary</servertype>
	<connection>
		<display>RO Offline</display>
		<address>$Ip</address>
		<port>6900</port>
		<version>55</version>
		<langtype>1</langtype>
		<registrationweb></registrationweb>
		<aid>
			<admin>2000000</admin>
		</aid>
	</connection>
</clientinfo>
"@ | Set-Content -Path $clientInfo -Encoding UTF8
    }

    return $Ip
}
