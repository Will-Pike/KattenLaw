@echo off
REM Katten Partners App Launcher
REM This script starts the Node.js server and opens Chrome in fullscreen

echo Starting Katten Partners Application...
echo.

REM Change to the application directory
cd /d "c:\Code\KattenLaw"

REM Check if Node.js is installed
node --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Node.js is not installed or not in PATH
    echo Please install Node.js from https://nodejs.org
    pause
    exit /b 1
)

REM Check if package.json exists
if not exist "package.json" (
    echo ERROR: package.json not found in current directory
    echo Make sure you're in the correct application folder
    pause
    exit /b 1
)

REM Install dependencies if node_modules doesn't exist
if not exist "node_modules" (
    echo Installing dependencies...
    npm install
    if %errorlevel% neq 0 (
        echo ERROR: Failed to install dependencies
        pause
        exit /b 1
    )
    echo.
)

REM Start the server in the background
echo Starting server on http://localhost:3000...
start /min "Katten Server" cmd /c "node server.js"

REM Wait a moment for the server to start
timeout /t 3 /nobreak >nul

REM Try to open Chrome in fullscreen mode
echo Opening application in browser...

REM First try Chrome (most common)
where chrome.exe >nul 2>&1
if %errorlevel% equ 0 (
    start "" "chrome.exe" --start-fullscreen --app=http://localhost:3000
    goto :success
)

REM Try Chrome in Program Files
if exist "C:\Program Files\Google\Chrome\Application\chrome.exe" (
    start "" "C:\Program Files\Google\Chrome\Application\chrome.exe" --start-fullscreen --app=http://localhost:3000
    goto :success
)

REM Try Chrome in Program Files (x86)
if exist "C:\Program Files (x86)\Google\Chrome\Application\chrome.exe" (
    start "" "C:\Program Files (x86)\Google\Chrome\Application\chrome.exe" --start-fullscreen --app=http://localhost:3000
    goto :success
)

REM Try Microsoft Edge
where msedge.exe >nul 2>&1
if %errorlevel% equ 0 (
    start "" "msedge.exe" --start-fullscreen --app=http://localhost:3000
    goto :success
)

REM Try Edge in Program Files
if exist "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe" (
    start "" "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe" --start-fullscreen --app=http://localhost:3000
    goto :success
)

REM Fallback to default browser
echo Opening in default browser...
start "" http://localhost:3000

:success
echo.
echo ========================================
echo  Katten Partners App is now running!
echo ========================================
echo  Server: http://localhost:3000
echo  Browser should open automatically
echo.
echo  To stop the server, close this window
echo  or press Ctrl+C in the server window
echo ========================================
echo.

REM Keep the command window open so user can see status
pause

REM When user presses a key, try to stop the server gracefully
echo Stopping server...
taskkill /f /im node.exe /t >nul 2>&1
echo Server stopped.
