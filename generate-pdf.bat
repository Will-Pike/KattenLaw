@echo off
REM Generate Partner Modal Screenshots and PDF
echo ========================================
echo  Partner Modal Screenshot Generator
echo ========================================
echo.

REM Change to the application directory
cd /d "c:\Code\KattenLaw"

REM Check if server is running on port 3000
echo Checking if server is running...
netstat -an | find "3000" | find "LISTENING" >nul
if %errorlevel% neq 0 (
    echo.
    echo WARNING: Server may not be running on port 3000
    echo Please make sure to start the server first using:
    echo   start-katten-app.bat
    echo.
    echo Press any key to continue anyway, or Ctrl+C to exit...
    pause >nul
    echo.
)

REM Install required packages for screenshot generation
echo Installing screenshot dependencies...
npm install puppeteer pdfkit --save-dev
if %errorlevel% neq 0 (
    echo ERROR: Failed to install dependencies
    pause
    exit /b 1
)

echo.
echo Choose PDF layout:
echo 1. Four modals per page (recommended - compact)
echo 2. Two modals per page (medium size)
echo 3. One modal per page (large, detailed)
echo.
set /p choice="Enter your choice (1, 2, or 3): "

echo.
echo TIP: For best results with portrait touchscreen apps:
echo - If possible, rotate one monitor to portrait mode
echo - Or run this on the same portrait touchscreen where the app will be used
echo.

if "%choice%"=="3" (
    echo.
    echo Generating PDF with one modal per page...
    node generate-screenshots.js --one-per-page --keep-screenshots
) else if "%choice%"=="2" (
    echo.
    echo Generating PDF with two modals per page...
    node generate-screenshots.js --two-per-page --keep-screenshots
) else (
    echo.
    echo Generating PDF with four modals per page...
    node generate-screenshots.js --four-per-page --keep-screenshots
)

if %errorlevel% equ 0 (
    echo.
    echo ========================================
    echo  SUCCESS! PDF has been generated
    echo ========================================
    echo.
    echo Opening the output folder...
    start "" "c:\Code\KattenLaw\output"
    echo.
) else (
    echo.
    echo ========================================
    echo  ERROR: PDF generation failed
    echo ========================================
    echo.
)

pause
