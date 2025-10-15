@echo off
echo ====================================
echo   Katten Partner Directory - 4K
echo   HIGH PERFORMANCE MODE (No Safe Mode)
echo ====================================
echo.

REM Check if Node.js is installed
node --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Node.js is not installed or not in PATH
    echo Please install Node.js from https://nodejs.org/
    pause
    exit /b 1
)

REM Check if npm packages are installed
if not exist "node_modules" (
    echo Installing npm packages...
    npm install
    if %errorlevel% neq 0 (
        echo ERROR: Failed to install npm packages
        pause
        exit /b 1
    )
    echo.
)

echo Starting server for 4K display...
echo.
echo Server will start on: http://localhost:3000
echo Optimized for: 2160x3840 resolution
echo.

REM Start the server
start /B npm start

REM Wait for server to start
timeout /t 3 /nobreak >nul

REM Set Chrome flags for high performance (may cause tearing on some systems)
echo Using high performance mode (full GPU acceleration)...
set chromeFlags=--kiosk --force-device-scale-factor=2
set edgeFlags=--kiosk --force-device-scale-factor=2

REM Launch browser in fullscreen mode
echo Launching browser in fullscreen mode...

REM Try Chrome first
where chrome >nul 2>&1
if %errorlevel% equ 0 (
    start chrome %chromeFlags% "http://localhost:3000"
    goto :launched
)

REM Try Chrome via Program Files
if exist "%ProgramFiles%\Google\Chrome\Application\chrome.exe" (
    start "" "%ProgramFiles%\Google\Chrome\Application\chrome.exe" %chromeFlags% "http://localhost:3000"
    goto :launched
)

REM Try Chrome via Program Files (x86)
if exist "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe" (
    start "" "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe" %chromeFlags% "http://localhost:3000"
    goto :launched
)

REM Try Microsoft Edge
where msedge >nul 2>&1
if %errorlevel% equ 0 (
    start msedge %edgeFlags% "http://localhost:3000"
    goto :launched
)

REM Try Edge via Program Files
if exist "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" (
    start "" "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" %edgeFlags% "http://localhost:3000"
    goto :launched
)

REM Fallback to default browser
echo No Chrome or Edge found, using default browser...
start "http://localhost:3000"

:launched
echo.
echo ====================================
echo   Application Started Successfully!
echo ====================================
echo.
echo The Katten Partner Directory is now running optimized for 4K displays
echo.
echo To stop the server:
echo 1. Close this window OR
echo 2. Press Ctrl+C in this window
echo.
echo Display Configuration:
echo - Target Resolution: 2160x3840
echo - Scaling Factor: 2x
echo - Browser: Fullscreen/Kiosk mode
echo - Safe Mode: Disabled (maximum performance)
echo.
echo NOTE: If you experience display tearing, use start-4k-app.bat instead
echo.
pause
