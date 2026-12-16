@echo off
setlocal EnableExtensions
title Anonymize log

rem --- run from the script's own folder, whatever the caller's CWD is ---
cd /d "%~dp0"

where python >nul 2>&1
if errorlevel 1 (
  echo  python was not found on PATH.
  echo  Install Python 3, or run directly:  python "%~dp0anonymize.py" --help
  echo.
  pause
  exit /b 3
)

if "%~1"=="" (
  echo  Usage:   Anonymize.cmd ^<logfile^>
  echo           Anonymize.cmd --show
  echo.
  echo  Reads the log and writes sanitised text to ^<same-name^>.safe
  echo  next to it. The original is never modified.
  echo.
  pause
  exit /b 2
)

for %%F in ("%~1") do set "OUT=%%~dpF%%~nF.safe"

echo  Input :  %~1
echo  Output:  %OUT%
echo.

python "%~dp0anonymize.py" --report "%~1" > "%OUT%"
set "RC=%ERRORLEVEL%"

echo.
if "%RC%"=="0" (
  echo  Done. Read the counts above, open the .safe file, THEN share it.
) else (
  echo  FAILED, exit code %RC%. The original was left untouched.
)
echo.
pause
endlocal & exit /b %RC%
