@echo off
REM MonitorsTwo CSEC Lab - Reset Lab (Windows)

echo ========================================
echo MonitorsTwo CSEC Lab - Reset
echo ========================================
echo.

cd /d "%~dp0..\lab"

echo [INFO] Stopping containers...
docker compose stop

echo [INFO] Removing containers...
docker compose rm -f

echo [INFO] Starting fresh containers...
docker compose up -d

echo.
echo [INFO] Generating new CSEC flags...

REM Generate random flags
for /f %%i in ('powershell -Command "[guid]::NewGuid().ToString('N').Substring(0,16)"') do set USER_FLAG=%%i
for /f %%i in ('powershell -Command "[guid]::NewGuid().ToString('N').Substring(0,16)"') do set ROOT_FLAG=%%i

set USER_FLAG=CSEC{user_%USER_FLAG%}
set ROOT_FLAG=CSEC{root_%ROOT_FLAG%}

echo User Flag: %USER_FLAG%
echo Root Flag: %ROOT_FLAG%

REM Wait for container to be ready
timeout /t 10 /nobreak >nul

REM Write USER flag (reachable right after the web RCE)
docker exec lab-cacti-portable bash -c "echo '%USER_FLAG%' > /var/www/html/flag_user.txt && chmod 644 /var/www/html/flag_user.txt"
if %errorlevel% neq 0 (
    echo [WARNING] Could not write the user flag - check "docker ps" for the container.
)

REM Write ROOT flag (root-owned, requires the SUID capsh escalation)
docker exec lab-cacti-portable bash -c "echo '%ROOT_FLAG%' > /root/flag_root.txt && chown root:root /root/flag_root.txt && chmod 600 /root/flag_root.txt"
if %errorlevel% neq 0 (
    echo [WARNING] Could not write the root flag - check "docker ps" for the container.
)

REM Save flags locally (facilitator's answer key)
echo %USER_FLAG% > flags.txt
echo %ROOT_FLAG% >> flags.txt

echo.
echo ========================================
echo Lab Reset Complete!
echo ========================================
echo.
echo New flags saved to: lab\flags.txt
echo Access at: http://localhost:8080/cacti/
echo Login: admin / admin
echo.
pause
