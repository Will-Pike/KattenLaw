@echo off
echo ====================================
echo   Chrome Fullscreen Troubleshooter
echo   Fixing Display Tearing Issues
echo ====================================
echo.

echo This script will test different Chrome configurations to fix display tearing.
echo.

REM Check if server is running
curl -s http://localhost:3000 >nul 2>&1
if %errorlevel% neq 0 (
    echo Starting server first...
    start /B npm start
    timeout /t 3 /nobreak >nul
)

echo Testing Configuration 1: Disable Hardware Acceleration
echo Press any key to test, then close Chrome and return here to try next option
pause >nul

REM Test 1: Disable hardware acceleration
start chrome --kiosk --disable-gpu --disable-hardware-acceleration --disable-software-rasterizer "http://localhost:3000"
echo.
echo Did this fix the tearing? (Y/N)
set /p test1="Test 1 result: "
echo.

if /i "%test1%"=="Y" (
    echo SUCCESS: Hardware acceleration was the issue.
    echo Use this command going forward:
    echo chrome --kiosk --disable-gpu --disable-hardware-acceleration "http://localhost:3000"
    pause
    exit /b 0
)

echo Testing Configuration 2: Force GPU Compositing
echo Press any key to test, then close Chrome and return here to try next option
pause >nul

REM Test 2: Force GPU compositing with different flags
start chrome --kiosk --enable-gpu-compositing --disable-gpu-sandbox --ignore-gpu-blacklist "http://localhost:3000"
echo.
echo Did this fix the tearing? (Y/N)
set /p test2="Test 2 result: "
echo.

if /i "%test2%"=="Y" (
    echo SUCCESS: GPU compositing flags fixed the issue.
    echo Use this command going forward:
    echo chrome --kiosk --enable-gpu-compositing --disable-gpu-sandbox --ignore-gpu-blacklist "http://localhost:3000"
    pause
    exit /b 0
)

echo Testing Configuration 3: V-Sync and Frame Rate
echo Press any key to test, then close Chrome and return here to try next option
pause >nul

REM Test 3: V-Sync and frame rate control
start chrome --kiosk --disable-frame-rate-limit --disable-gpu-vsync --max-gum-fps=60 "http://localhost:3000"
echo.
echo Did this fix the tearing? (Y/N)
set /p test3="Test 3 result: "
echo.

if /i "%test3%"=="Y" (
    echo SUCCESS: V-Sync/frame rate settings fixed the issue.
    echo Use this command going forward:
    echo chrome --kiosk --disable-frame-rate-limit --disable-gpu-vsync --max-gum-fps=60 "http://localhost:3000"
    pause
    exit /b 0
)

echo Testing Configuration 4: Software Rendering Only
echo Press any key to test, then close Chrome and return here to try next option
pause >nul

REM Test 4: Pure software rendering
start chrome --kiosk --disable-gpu --disable-gpu-compositing --enable-software-compositing "http://localhost:3000"
echo.
echo Did this fix the tearing? (Y/N)
set /p test4="Test 4 result: "
echo.

if /i "%test4%"=="Y" (
    echo SUCCESS: Software rendering fixed the issue.
    echo Use this command going forward:
    echo chrome --kiosk --disable-gpu --disable-gpu-compositing --enable-software-compositing "http://localhost:3000"
    pause
    exit /b 0
)

echo Testing Configuration 5: Microsoft Edge Alternative
echo Press any key to test Edge instead of Chrome
pause >nul

REM Test 5: Try Edge instead
where msedge >nul 2>&1
if %errorlevel% equ 0 (
    start msedge --kiosk --disable-gpu --disable-hardware-acceleration "http://localhost:3000"
) else (
    if exist "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" (
        start "" "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" --kiosk --disable-gpu --disable-hardware-acceleration "http://localhost:3000"
    ) else (
        echo Edge not found, skipping this test
        goto final_recommendations
    )
)

echo.
echo Did Edge work better than Chrome? (Y/N)
set /p test5="Test 5 result: "
echo.

if /i "%test5%"=="Y" (
    echo SUCCESS: Microsoft Edge works better for your system.
    echo Use Edge going forward instead of Chrome.
    pause
    exit /b 0
)

:final_recommendations
echo.
echo ====================================
echo   Additional Troubleshooting Steps
echo ====================================
echo.
echo If none of the above worked, try these system-level fixes:
echo.
echo 1. UPDATE GRAPHICS DRIVERS:
echo    - Visit your graphics card manufacturer's website
echo    - Download latest drivers for your specific GPU
echo    - Restart after installation
echo.
echo 2. WINDOWS DISPLAY SETTINGS:
echo    - Right-click desktop ^> Display Settings
echo    - Try different resolution temporarily
echo    - Check "Advanced display settings"
echo    - Disable "Hardware-accelerated GPU scheduling" if available
echo.
echo 3. CHROME FLAGS (Advanced):
echo    - Type: chrome://flags in address bar
echo    - Search for and disable: "Hardware-accelerated video decode"
echo    - Search for and disable: "GPU rasterization"
echo    - Restart Chrome
echo.
echo 4. SYSTEM COMPATIBILITY:
echo    - Check Windows Update for system updates
echo    - Run: sfc /scannow in admin command prompt
echo    - Consider testing on different monitor if available
echo.
echo 5. ALTERNATIVE APPROACH:
echo    - Use windowed mode instead of fullscreen
echo    - Use F11 to go fullscreen after page loads
echo    - Consider different browser (Firefox, Edge)
echo.
pause
