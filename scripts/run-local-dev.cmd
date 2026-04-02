@echo off
setlocal

cd /d "%~dp0.."

set "MODE=%~1"
if "%MODE%"=="" set "MODE=local"

set "PORT=%~2"
if "%PORT%"=="" set "PORT=8788"

set "npm_config_cache=%CD%\.npm-cache"

if not exist ".dev.vars" (
  if exist ".dev.vars.example" (
    copy /Y ".dev.vars.example" ".dev.vars" >nul
  )
)

call :resolve_wrangler
if errorlevel 1 exit /b 1

if /I "%MODE%"=="remote" (
  echo Starting Freemail remote dev server on http://127.0.0.1:%PORT%
  %WRANGLER_CMD% dev --remote --port %PORT%
) else (
  echo Starting Freemail local dev server on http://127.0.0.1:%PORT%
  %WRANGLER_CMD% dev --local --port %PORT%
)

exit /b %errorlevel%

:resolve_wrangler
if exist "%CD%\node_modules\.bin\wrangler.cmd" (
  set "WRANGLER_CMD=%CD%\node_modules\.bin\wrangler.cmd"
  exit /b 0
)

where wrangler >nul 2>&1
if not errorlevel 1 (
  set "WRANGLER_CMD=wrangler"
  exit /b 0
)

where npx >nul 2>&1
if not errorlevel 1 (
  set "WRANGLER_CMD=npx --yes wrangler@3.88.0"
  exit /b 0
)

echo Wrangler was not found.
echo Install it with npm install --save-dev wrangler@3.88.0
echo or use a globally installed wrangler.
exit /b 1
