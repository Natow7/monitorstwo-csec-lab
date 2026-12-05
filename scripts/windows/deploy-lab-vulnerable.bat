@echo off
REM MonitorsTwo CSEC Lab - Vulnerable Docker Deployment (Windows)
REM Created by: Natnael Tariku

echo ========================================
echo MonitorsTwo CSEC Lab - Vulnerable Mode
echo ========================================
echo.
echo [WARNING] Vulnerable Docker mode is NOT SUPPORTED on Windows!
echo.
echo Reason: Docker Desktop for Windows runs Docker inside WSL2 (Linux VM).
echo         Downgrading Docker version inside WSL2 is complex and unstable.
echo.
echo [RECOMMENDATION] Use simulated mode instead:
echo   .\scripts\windows\deploy-lab-simulated.bat
echo.
echo Simulated mode:
echo   - Works on ANY Docker version
echo   - Teaches identical exploitation techniques
echo   - Safe and stable on Windows
echo   - Functionally equivalent to vulnerable mode
echo.
echo ========================================
echo.
echo Do you want to continue with SIMULATED mode instead? (Y/N)
set /p choice="> "

if /i "%choice%"=="Y" (
    echo.
    echo [INFO] Launching simulated deployment...
    call "%~dp0deploy-lab-simulated.bat"
) else (
    echo.
    echo [INFO] Deployment cancelled.
    echo.
    echo For vulnerable mode, please use a Linux system:
    echo   sudo ./scripts/linux/deploy-lab-vulnerable.sh
    echo.
)

pause
