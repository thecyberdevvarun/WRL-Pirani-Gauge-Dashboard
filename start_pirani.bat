
@echo off
setlocal EnableExtensions

title WRL Pirani Gauge Dashboard

REM ==========================================
REM Configuration
REM ==========================================

set "ROOT=C:\Users\vaccumloop3\Desktop\WRL-Pirani-Gauge-Dashboard"
set "CLIENT=%ROOT%\client"
set "APP=%ROOT%\app.py"
set "PROCESS_NAME=pirani-dashboard"

echo.
echo ==========================================
echo    WRL Pirani Gauge Dashboard Launcher
echo ==========================================
echo.

REM ==========================================
REM Check project directories
REM ==========================================

if not exist "%ROOT%" (
    echo ERROR: Project directory not found.
    goto :ERROR
)

if not exist "%CLIENT%\package.json" (
    echo ERROR: Frontend package.json not found.
    goto :ERROR
)

if not exist "%APP%" (
    echo ERROR: app.py not found.
    goto :ERROR
)

REM ==========================================
REM Check Node.js and npm
REM ==========================================

where node >nul 2>&1
if errorlevel 1 (
    echo ERROR: Node.js is not installed.
    goto :ERROR
)

where npm >nul 2>&1
if errorlevel 1 (
    echo ERROR: npm is not installed.
    goto :ERROR
)

REM ==========================================
REM Install frontend dependencies
REM ==========================================

echo [1/5] Installing frontend dependencies...

cd /d "%CLIENT%" || goto :ERROR

if not exist "node_modules" (
    call npm install
    if errorlevel 1 goto :ERROR
)

REM ==========================================
REM Build frontend
REM ==========================================

echo.
echo [2/5] Building frontend...

call npm run build
if errorlevel 1 goto :ERROR

REM ==========================================
REM Check Python
REM ==========================================

echo.
echo [3/5] Checking Python...

where python >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python not found in PATH.
    goto :ERROR
)

python --version
if errorlevel 1 goto :ERROR

REM ==========================================
REM Check PM2
REM ==========================================

echo.
echo [4/5] Checking PM2...

where pm2 >nul 2>&1

if errorlevel 1 (
    echo Installing PM2 globally...
    call npm install -g pm2
    if errorlevel 1 goto :ERROR
)

REM ==========================================
REM Start or restart Python application
REM ==========================================

echo.
echo [5/5] Starting dashboard...

cd /d "%ROOT%" || goto :ERROR

call pm2 describe %PROCESS_NAME% >nul 2>&1

if errorlevel 1 (
    echo Starting new PM2 process...

    call pm2 start "%APP%" ^
        --name "%PROCESS_NAME%" ^
        --interpreter python ^
        --restart-delay 5000 ^
        --time

    if errorlevel 1 goto :ERROR

) else (
    echo Restarting existing PM2 process...

    call pm2 restart "%PROCESS_NAME%"

    if errorlevel 1 goto :ERROR
)

REM ==========================================
REM Save PM2 process list
REM ==========================================

call pm2 save

if errorlevel 1 (
    echo WARNING: Could not save PM2 process list.
)

echo.
echo ==========================================
echo       DASHBOARD STARTED SUCCESSFULLY
echo ==========================================
echo.
echo PM2 Status:
call pm2 list

echo.
echo View logs:
echo pm2 logs %PROCESS_NAME%
echo.
echo ==========================================

pause
exit /b 0

:ERROR

echo.
echo ==========================================
echo ERROR: Dashboard startup failed!
echo ==========================================
echo.
echo Check the error displayed above.
echo.
pause
exit /b 1
