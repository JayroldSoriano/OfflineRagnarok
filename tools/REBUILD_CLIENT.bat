@echo off
setlocal EnableDelayedExpansion
REM ===========================================================================
REM REBUILD_CLIENT.bat - rebuild the WARP-patched client EXE with the FULL
REM patch session (v3), including the root-cause fix "No1and1Arg".
REM
REM Background (2026-07-25 analysis):
REM   * client\RagexeRE.epi proved the deployed EXE only had 13 of the
REM     intended patches - No1and1Arg, NoGGuard, NoHShield, NoCDefender,
REM     NoLoginEncr, RestoreClientInfo, DataFolderFirst, GRFsFromIni were
REM     all MISSING.
REM   * The blank Error dialog is the client's missing-launcher-argument
REM     error, whose message string is blank by design (see WARP script
REM     CustomMissingLauncherMsg.qjs). No1and1Arg removes that check.
REM   * The old console run failed ("tools\WARP\Patches.yml is inaccessible"),
REM     so this script runs WARP_console from INSIDE WARP-rock_win32, where
REM     the GUI has already proven Patches.yml loads.
REM ===========================================================================

set "ROOT=C:\Users\tobyroman\Desktop\RO_Offline"
set "WARPDIR=%ROOT%\tools\WARP\WARP-rock_win32"
set "CLIENT=%ROOT%\client"
set "SESSION=%WARPDIR%\ro_offline_session.yml"

echo === [1/6] Killing any running clients...
taskkill /F /IM RO.exe >nul 2>&1
taskkill /F /IM RagexeRE.exe >nul 2>&1
taskkill /F /IM Ragexe.exe >nul 2>&1

echo === [2/6] Removing stale outputs...
if exist "%CLIENT%\RagexeRE.exe" del /f "%CLIENT%\RagexeRE.exe"
if exist "%CLIENT%\RagexeRE.epi" del /f "%CLIENT%\RagexeRE.epi"
if exist "%CLIENT%\RO.exe.lockedbak" del /f "%CLIENT%\RO.exe.lockedbak" 2>nul

echo === [3/6] Running WARP console (cwd = WARP-rock_win32)...
pushd "%WARPDIR%"
WARP_console.exe -using "%SESSION%"
set WARPRC=%ERRORLEVEL%
popd
if not exist "%CLIENT%\RagexeRE.exe" (
    echo [FAIL] WARP did not produce %CLIENT%\RagexeRE.exe ^(rc=%WARPRC%^).
    echo        Check %WARPDIR%\warp_err.txt and SkippedPatches.log
    exit /b 1
)

echo === [4/6] Verifying critical patches inside client\RagexeRE.epi...
set MISSING=
REM Note: GRFsFromIni + EnableDnsSupport crash this 2021-11-03 Sakray EXE (AV) — do not require them.
REM NoGGuard/NoHShield/NoCDefender validate-skip on this EXE (no GG strings) — harmless.
REM NoLoginOTP is the post-login AV fix (skips OTP/TokenAgency login) — if it is
REM missing, the client will crash after entering credentials (edx=0, stack 127.0.0.1:6900).
for %%P in (No1and1Arg DataFolderFirst LoadKrExtSettings NoPacketEncr NoLoginOTP NoHardCodedAddr) do (
    findstr /C:"%%P" "%CLIENT%\RagexeRE.epi" >nul 2>&1
    if errorlevel 1 set "MISSING=!MISSING! %%P"
)
if defined MISSING (
    echo [WARN] These patches are NOT recorded in the .epi:%MISSING%
    echo        No1and1Arg missing  = blank Error returns.
    echo        NoLoginOTP missing  = post-login ACCESS_VIOLATION returns.
    echo        See %WARPDIR%\SkippedPatches.log for why a patch was skipped.
) else (
    echo [OK] All critical patches present.
)

echo === [5/6] Embedding asInvoker manifest (mt.exe)...
where mt.exe >nul 2>&1
if errorlevel 1 (
    echo [WARN] mt.exe not on PATH - locate it in the Windows SDK and run:
    echo   mt.exe -manifest "%ROOT%\tools\ro_asinvoker.manifest" -outputresource:"%CLIENT%\RagexeRE.exe;#1"
) else (
    mt.exe -nologo -manifest "%ROOT%\tools\ro_asinvoker.manifest" -outputresource:"%CLIENT%\RagexeRE.exe;#1"
    if errorlevel 1 (echo [WARN] mt.exe failed - EXE may request elevation.) else (echo [OK] manifest embedded.)
)

echo === [6/6] Deploying as RO.exe...
copy /y "%CLIENT%\RagexeRE.exe" "%CLIENT%\RO.exe" >nul
if exist "%CLIENT%\RagexeRE.epi" copy /y "%CLIENT%\RagexeRE.epi" "%CLIENT%\RO.epi" >nul

echo.
echo Done. Next steps:
echo   1. "%ROOT%\START SERVER.bat"   (if not already running)
echo   2. "%CLIENT%\LAUNCH_RO.bat"    (starts RO.exe with cwd + 1sak1 token)
echo   3. Login admin / admin1  (password must be 6+ characters)
echo.
echo If a dialog appears now, it will have REAL text (CustomMissingLauncherMsg)
echo instead of the old blank one - report that text back.
endlocal
