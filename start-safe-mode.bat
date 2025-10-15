@echo off
echo ====================================
echo   Alternative Launcher - No Tearing
echo   Safe Mode for Display Issues
echo ====================================
echo.

REM Check if server is running
curl -s http://localhost:3000 >nul 2>&1
if %errorlevel% neq 0 (
    echo Starting server...
    start /B npm start
    timeout /t 3 /nobreak >nul
    echo Server started.
    echo.
)

echo Select launch mode:
echo.
echo 1. Safe Mode - Disable all GPU acceleration (RECOMMENDED for tearing issues)
echo 2. Software Rendering - Pure CPU rendering
echo 3. Edge Browser - Alternative to Chrome
echo 4. Windowed Mode - Large window instead of fullscreen
echo 5. Standard Chrome - Original method (for comparison)
echo.
set /p mode="Enter choice (1-5, default is 1): "

if "%mode%"=="" set mode=1

if "%mode%"=="1" goto safe_mode
if "%mode%"=="2" goto software_mode
if "%mode%"=="3" goto edge_mode
if "%mode%"=="4" goto windowed_mode
if "%mode%"=="5" goto standard_mode

echo Invalid choice, using Safe Mode
goto safe_mode

:safe_mode
echo.
echo Launching in Safe Mode (GPU acceleration disabled)...
echo This should eliminate display tearing issues.
echo.
start chrome --kiosk --disable-gpu --disable-hardware-acceleration --disable-gpu-compositing --disable-software-rasterizer --disable-gpu-sandbox "http://localhost:3000"
goto success

:software_mode
echo.
echo Launching with Software Rendering...
echo Using CPU instead of GPU for all rendering.
echo.
start chrome --kiosk --disable-gpu --disable-gpu-compositing --enable-software-compositing --disable-hardware-acceleration "http://localhost:3000"
goto success

:edge_mode
echo.
echo Launching with Microsoft Edge...
echo Edge sometimes handles display issues better than Chrome.
echo.
where msedge >nul 2>&1
if %errorlevel% equ 0 (
    start msedge --kiosk --disable-gpu --disable-hardware-acceleration "http://localhost:3000"
) else (
    if exist "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" (
        start "" "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" --kiosk --disable-gpu --disable-hardware-acceleration "http://localhost:3000"
    ) else (
        echo ERROR: Microsoft Edge not found
        echo Falling back to Chrome Safe Mode...
        start chrome --kiosk --disable-gpu --disable-hardware-acceleration "http://localhost:3000"
    )
)
goto success

:windowed_mode
echo.
echo Launching in Windowed Mode...
echo Large window that you can manually fullscreen with F11.
echo.
start chrome --start-maximized --disable-gpu --disable-hardware-acceleration "http://localhost:3000"
echo.
echo TIP: Press F11 in the browser window to go fullscreen
goto success

:standard_mode
echo.
echo Launching Standard Chrome (for comparison)...
echo This is the original method that may have tearing issues.
echo.
start chrome --kiosk --force-device-scale-factor=2 "http://localhost:3000"
goto success

:success
echo.
echo ====================================
echo   Browser Launched Successfully
echo ====================================
echo.
echo If you still experience tearing:
echo 1. Close the browser
echo 2. Run: fix-chrome-tearing.bat
echo 3. Try updating your graphics drivers
echo 4. Check Windows display settings
echo.
echo To stop the server: Close this window or press Ctrl+C
echo.
pause
