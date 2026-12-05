@echo off
REM MonitorsTwo CSEC Lab - Start Lab (Windows)

echo Starting MonitorsTwo CSEC Lab...
echo.

cd /d "%~dp0..\lab"
docker-compose start

if %errorlevel% equ 0 (
    echo.
    echo [SUCCESS] Lab started!
    echo Access at: http://localhost:8080/cacti/
    echo.
) else (
    echo [ERROR] Failed to start lab!
)

pause
