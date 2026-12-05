@echo off
REM MonitorsTwo CSEC Lab - Stop Lab (Windows)

echo Stopping MonitorsTwo CSEC Lab...
echo.

cd /d "%~dp0..\lab"
docker-compose stop

if %errorlevel% equ 0 (
    echo.
    echo [SUCCESS] Lab stopped!
    echo Use start-lab.bat to restart.
    echo.
) else (
    echo [ERROR] Failed to stop lab!
)

pause
