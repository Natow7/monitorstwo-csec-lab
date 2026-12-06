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
docker compose up -d --build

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

REM Write USER flag into the container (reachable right after the web RCE,
REM readable by the www-data user the RCE lands you as).
docker exec lab-cacti-portable bash -c "echo '%USER_FLAG%' > /var/www/html/flag_user.txt && chmod 644 /var/www/html/flag_user.txt"
if %errorlevel% neq 0 (
    echo [WARNING] Could not write the user flag into the container.
    echo           Container "lab-cacti-portable" may not be running yet - check "docker ps".
)

REM Write ROOT flag into the container, root-owned and unreadable by
REM www-data - this is only reachable via the SUID capsh escalation
REM ^(the in-container "Container Root" stage^), since a real host-level
REM Docker Engine escape isn't safe or practical on Windows/WSL2.
docker exec lab-cacti-portable bash -c "echo '%ROOT_FLAG%' > /root/flag_root.txt && chown root:root /root/flag_root.txt && chmod 600 /root/flag_root.txt"
if %errorlevel% neq 0 (
    echo [WARNING] Could not write the root flag into the container.
    echo           Container "lab-cacti-portable" may not be running yet - check "docker ps".
)

REM Save flags locally (facilitator's answer key - not reachable by attendees)
echo %USER_FLAG% > flags.txt
echo %ROOT_FLAG% >> flags.txt

echo.
echo ========================================
echo Lab Deployment Complete!
echo ========================================
echo.
echo Access the lab at: http://localhost:8080/cacti/
echo   (or http://YOUR-LAN-IP:8080/cacti/ for attendees on the same network)
echo Login: admin / admin
echo   ^(Cacti may prompt you to set a new password on first login - that's normal^)
echo.
echo User flag:  /var/www/html/flag_user.txt  ^(reachable right after the RCE^)
echo Root flag:  /root/flag_root.txt  ^(requires the SUID capsh escalation^)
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
