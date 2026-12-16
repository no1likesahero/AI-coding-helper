@echo off
setlocal EnableExtensions
title Validate-WslDesktop

rem --- failure #3 fix: run from the script's own folder ---
cd /d "%~dp0"

rem --- failure #4 fix: refuse to run under a blocking policy ---
powershell -NoProfile -Command "if ((Get-ExecutionPolicy -Scope Process) -eq 'Restricted') { exit 1 }" || (
  echo Execution policy is blocking this script.
  echo Re-run from PowerShell with:
  echo   powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Validate-WslDesktop.ps1"
  pause
  exit /b 3
)

rem --- default: validation only. Pass -Fix to let it start xrdp. ---
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Validate-WslDesktop.ps1" %*
set "RC=%ERRORLEVEL%"

echo.
echo ============================================================
echo  Exit code: %RC%
if "%RC%"=="0" echo  All checks passed. Connect: mstsc -^> localhost:3390
if "%RC%"=="1" echo  One or more checks failed. See the red FAIL lines + hints above.
if "%RC%"=="3" echo  Prerequisite missing - install WSL/Ubuntu first (see message above).
if "%RC%"=="4" echo  Bad arguments - check for unfilled placeholders.
echo  Log saved under: %TEMP%
echo ============================================================
echo.

rem --- failure #4 fix: keep the window open ---
pause
endlocal & exit /b %RC%
