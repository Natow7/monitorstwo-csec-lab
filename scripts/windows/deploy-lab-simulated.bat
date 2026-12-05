@echo off
REM MonitorsTwo CSEC Lab - Simulated Deployment (Windows)
REM Created by: Natnael Tariku

echo ========================================
echo MonitorsTwo CSEC Lab - Simulated Mode
echo ========================================
echo.

REM Check if Docker is running
docker info >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Docker is not running!
    echo Please start Docker Desktop and try again.
    pause
    exit /b 1
)

echo [INFO] Docker is running
echo.

REM Navigate to lab directory
cd /d "%~dp0..\lab"

echo [INFO] Building and starting containers...
docker-compose up -d --build

if %errorlevel% neq 0 (
    echo [ERROR] Failed to start containers!
    pause
    exit /b 1
)

echo.
echo [SUCCESS] Containers started!
echo.
echo Waiting for services to initialize (60 seconds)...
timeout /t 60 /nobreak >nul

echo.
echo [INFO] Generating random CSEC flags...

REM Generate random flags (Windows-compatible)
for /f %%i in ('powershell -Command "[guid]::NewGuid().ToString('N').Substring(0,16)"') do set USER_FLAG=%%i
for /f %%i in ('powershell -Command "[guid]::NewGuid().ToString('N').Substring(0,16)"') do set ROOT_FLAG=%%i

set USER_FLAG=CSEC{user_%USER_FLAG%}
set ROOT_FLAG=CSEC{root_%ROOT_FLAG%}

echo User Flag: %USER_FLAG%
echo Root Flag: %ROOT_FLAG%

REM Write flags to container
docker exec lab-cacti-portable bash -c "echo '%USER_FLAG%' > /var/www/html/flag_user.txt && chmod 644 /var/www/html/flag_user.txt"

REM Save flags locally
echo %USER_FLAG% > flags.txt
echo %ROOT_FLAG% >> flags.txt

echo.
echo ========================================
echo Lab Deployment Complete!
echo ========================================
echo.
echo Access the lab at: http://localhost:8080/cacti/
echo Login: admin / admin123
echo.
echo Flags saved to: lab\flags.txt
echo.
echo NOTE: This is SIMULATED mode - functionally identical to vulnerable mode
echo       but safe for any Docker version.
echo.
echo [NEXT STEPS]
echo 1. Wait 30 more seconds for full initialization
echo 2. Open browser: http://localhost:8080/cacti/
echo 3. Start your exploitation!
echo.
pause
