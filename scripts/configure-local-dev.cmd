@echo off
setlocal

cd /d "%~dp0.."

set "DEFAULT_MAIL_DOMAIN=tpaimr.xyz"
set "DEFAULT_MAIL_SUBDOMAIN_POOL=m1,m2"
set "DEFAULT_ADMIN_NAME=admin"
set "DEFAULT_ADMIN_PASSWORD=freemail-admin-2026"
set "DEFAULT_GUEST_PASSWORD=freemail-guest-2026"
set "DEFAULT_SESSION_EXPIRE_DAYS=7"
set "DEFAULT_JWT_TOKEN=freemail-local-debug-%RANDOM%%RANDOM%%RANDOM%%RANDOM%"

if /I "%~1"=="--defaults" goto write_defaults

echo.
echo Freemail local development config
echo.

set /p "MAIL_DOMAIN=Local mail domain [%DEFAULT_MAIL_DOMAIN%]: "
if not defined MAIL_DOMAIN set "MAIL_DOMAIN=%DEFAULT_MAIL_DOMAIN%"

set /p "MAIL_SUBDOMAIN_POOL=Subdomain pool [%DEFAULT_MAIL_SUBDOMAIN_POOL%]: "
if not defined MAIL_SUBDOMAIN_POOL set "MAIL_SUBDOMAIN_POOL=%DEFAULT_MAIL_SUBDOMAIN_POOL%"

set /p "ADMIN_NAME=Admin username [%DEFAULT_ADMIN_NAME%]: "
if not defined ADMIN_NAME set "ADMIN_NAME=%DEFAULT_ADMIN_NAME%"

set /p "ADMIN_PASSWORD=Admin password [%DEFAULT_ADMIN_PASSWORD%]: "
if not defined ADMIN_PASSWORD set "ADMIN_PASSWORD=%DEFAULT_ADMIN_PASSWORD%"

set /p "GUEST_PASSWORD=Guest password [%DEFAULT_GUEST_PASSWORD%]: "
if not defined GUEST_PASSWORD set "GUEST_PASSWORD=%DEFAULT_GUEST_PASSWORD%"

set /p "SESSION_EXPIRE_DAYS=Session days [%DEFAULT_SESSION_EXPIRE_DAYS%]: "
if not defined SESSION_EXPIRE_DAYS set "SESSION_EXPIRE_DAYS=%DEFAULT_SESSION_EXPIRE_DAYS%"

set /p "RESEND_API_KEY=Resend API key [blank for local-only send disabled]: "
set "JWT_TOKEN=%DEFAULT_JWT_TOKEN%"
goto write_file

:write_defaults
set "MAIL_DOMAIN=%DEFAULT_MAIL_DOMAIN%"
set "MAIL_SUBDOMAIN_POOL=%DEFAULT_MAIL_SUBDOMAIN_POOL%"
set "ADMIN_NAME=%DEFAULT_ADMIN_NAME%"
set "ADMIN_PASSWORD=%DEFAULT_ADMIN_PASSWORD%"
set "GUEST_PASSWORD=%DEFAULT_GUEST_PASSWORD%"
set "SESSION_EXPIRE_DAYS=%DEFAULT_SESSION_EXPIRE_DAYS%"
set "RESEND_API_KEY="
set "JWT_TOKEN=%DEFAULT_JWT_TOKEN%"

:write_file
> ".dev.vars" (
  echo MAIL_DOMAIN=%MAIL_DOMAIN%
  echo MAIL_SUBDOMAIN_POOL=%MAIL_SUBDOMAIN_POOL%
  echo ADMIN_NAME=%ADMIN_NAME%
  echo ADMIN_PASSWORD=%ADMIN_PASSWORD%
  echo JWT_TOKEN=%JWT_TOKEN%
  echo GUEST_PASSWORD=%GUEST_PASSWORD%
  echo SESSION_EXPIRE_DAYS=%SESSION_EXPIRE_DAYS%
  echo RESEND_API_KEY=%RESEND_API_KEY%
)

echo.
echo Wrote .dev.vars
echo Local URL: http://127.0.0.1:8788
echo Admin login: %ADMIN_NAME%
if defined RESEND_API_KEY (
  echo Resend: enabled in .dev.vars
) else (
  echo Resend: disabled until RESEND_API_KEY is set
)
