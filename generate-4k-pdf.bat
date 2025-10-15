@echo off
echo ====================================
echo   Partner Screenshot Generator - 4K
echo   Optimized for 2160x3840 Display  
echo ====================================
echo.

REM Check if server is running
curl -s http://localhost:3000 >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Server is not running on localhost:3000
    echo Please start the server first with: npm start
    echo Or use: start-4k-app.bat
    pause
    exit /b 1
)

echo Server is running ✓
echo.

echo Select PDF layout:
echo 1. One modal per page (303 pages)
echo 2. Two modals per page (152 pages) 
echo 3. Four modals per page (76 pages) - RECOMMENDED for 4K
echo.
set /p choice="Enter your choice (1-3, default is 3): "

if "%choice%"=="" set choice=3
if "%choice%"=="1" set layout=--one-per-page
if "%choice%"=="2" set layout=--two-per-page  
if "%choice%"=="3" set layout=--four-per-page
if not defined layout (
    echo Invalid choice, using default: Four per page
    set layout=--four-per-page
)

echo.
echo Do you want to keep individual screenshot files? (Y/N, default is Y):
set /p keep="Keep screenshots: "
if "%keep%"=="" set keep=Y
if /i "%keep%"=="Y" set keeparg=--keep-screenshots
if /i "%keep%"=="N" set keeparg=

echo.
echo Starting 4K screenshot generation with layout: %layout%
echo.

REM Set environment variable for 4K scaling and run the generator
set USE_4K_SCALING=true
node generate-screenshots.js %layout% %keeparg% --4k

echo.
echo ====================================
echo   Screenshot Generation Complete!
echo ====================================
echo.
echo Check the output folder for:
echo - Multi-page PDF file
if /i "%keep%"=="Y" echo - Individual screenshot files
echo.
echo 4K Display Configuration:
echo - Resolution: 2160x3840
echo - Scale Factor: 2x  
echo - Enhanced image quality for high-resolution displays
echo.
pause
