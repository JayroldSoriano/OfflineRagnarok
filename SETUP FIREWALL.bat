@echo off
cd /d "%~dp0"
echo Run this once as Administrator to allow LAN players through Windows Firewall.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Setup-Firewall.ps1"
pause
