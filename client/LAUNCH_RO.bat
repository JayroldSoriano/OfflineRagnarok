@echo off
REM ---------------------------------------------------------------------------
REM Launch the RO Offline client the way the client actually expects:
REM   - working directory = this client folder
REM   - a launcher token ("1sak1") as argument
REM
REM Why the token: 2010+ clients that were NOT patched with WARP's
REM "No1and1Arg" show a BLANK Error dialog (#32770, empty Static text) and
REM exit when started without a 1rag1/1sak1-type argument. This was the root
REM cause of the blank Error on every previous launch attempt.
REM The rebuilt EXE (tools\REBUILD_CLIENT.bat) has No1and1Arg applied, so the
REM token is redundant there - but it is harmless, and it also makes the OLD
REM partially-patched EXE start, so we always pass it.
REM
REM This is a Sakray/RE build (RagexeRE.pdb), hence 1sak1. If it ever
REM misbehaves, try 1rag1 instead.
REM ---------------------------------------------------------------------------
cd /d "%~dp0"
if exist "RO.exe" (
    start "" "%~dp0RO.exe" 1sak1
) else if exist "RagexeRE.exe" (
    start "" "%~dp0RagexeRE.exe" 1sak1
) else (
    echo Neither RO.exe nor RagexeRE.exe found in %~dp0
    pause
)
