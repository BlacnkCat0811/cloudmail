@echo off
setlocal

set "PORT=%~1"
if "%PORT%"=="" set "PORT=8788"

taskkill /FI "WINDOWTITLE eq freemail-local-%PORT%" /F /T >nul 2>&1
taskkill /FI "WINDOWTITLE eq freemail-remote-%PORT%" /F /T >nul 2>&1

for /f "tokens=5" %%P in ('netstat -ano ^| findstr /R /C:":%PORT% .*LISTENING"') do (
  taskkill /PID %%P /F >nul 2>&1
)

echo Stopped Freemail dev server on port %PORT%.
