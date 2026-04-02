@echo off
setlocal

cd /d "%~dp0.."

if not exist ".dev.vars" (
  echo .dev.vars was not found.
  echo Run scripts\configure-local-dev.cmd first.
  exit /b 1
)

for /f "usebackq eol=# tokens=1* delims==" %%A in (".dev.vars") do (
  if not "%%A"=="" set "%%A=%%B"
)

set "PORT=%~1"
if "%PORT%"=="" set "PORT=8788"

set "TEST_TO=%~2"
if not defined TEST_TO set "TEST_TO=demo@%MAIL_DOMAIN%"

set "TEST_CODE=%~3"
if not defined TEST_CODE set "TEST_CODE=123456"

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$headers = @{ Authorization = ('Bearer ' + $env:JWT_TOKEN) }; " ^
  "$mailBody = @{ to = $env:TEST_TO; from = 'sender@example.com'; subject = ('Your code is ' + $env:TEST_CODE); text = ('Verification code: ' + $env:TEST_CODE); html = ('<p>Verification code: <b>' + $env:TEST_CODE + '</b></p>') } | ConvertTo-Json; " ^
  "$recv = Invoke-WebRequest -Uri ('http://127.0.0.1:' + $env:PORT + '/receive') -Method POST -Headers $headers -Body $mailBody -ContentType 'application/json' -UseBasicParsing; " ^
  "$session = New-Object Microsoft.PowerShell.Commands.WebRequestSession; " ^
  "$loginBody = @{ username = $env:ADMIN_NAME; password = $env:ADMIN_PASSWORD } | ConvertTo-Json; " ^
  "Invoke-WebRequest -Uri ('http://127.0.0.1:' + $env:PORT + '/api/login') -Method POST -Body $loginBody -ContentType 'application/json' -WebSession $session -UseBasicParsing | Out-Null; " ^
  "$emails = Invoke-WebRequest -Uri ('http://127.0.0.1:' + $env:PORT + '/api/emails?mailbox=' + [uri]::EscapeDataString($env:TEST_TO)) -WebSession $session -UseBasicParsing; " ^
  "Write-Host ('receive status: ' + $recv.StatusCode); " ^
  "Write-Host ('mailbox: ' + $env:TEST_TO); " ^
  "Write-Host ('emails: ' + $emails.Content)"
