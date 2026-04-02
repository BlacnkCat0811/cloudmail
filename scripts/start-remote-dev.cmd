@echo off
setlocal

cd /d "%~dp0.."

set "PORT=%~1"
if "%PORT%"=="" set "PORT=8788"
set "TITLE=freemail-remote-%PORT%"

if not exist ".dev.vars" (
  if exist ".dev.vars.example" (
    copy /Y ".dev.vars.example" ".dev.vars" >nul
  )
)

powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath 'cmd.exe' -WindowStyle Minimized -ArgumentList '/k', 'title %TITLE% && cd /d \"%CD%\" && call \"%CD%\scripts\run-local-dev.cmd\" remote %PORT%' | Out-Null"

echo Started Freemail remote dev in a separate window.
echo Window title: %TITLE%
echo URL: http://127.0.0.1:%PORT%
