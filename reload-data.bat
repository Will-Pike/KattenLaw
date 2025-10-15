@echo off
echo ====================================
echo   Partner Data Reload Utility
echo ====================================
echo.

REM Check if server is running
curl -s http://localhost:3000 >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Server is not running on localhost:3000
    echo Please start the server first with: npm start
    pause
    exit /b 1
)

echo Server is running ✓
echo.
echo Reloading partner data from spreadsheet...
echo.

REM Send reload request to server
curl -X POST http://localhost:3000/api/reload -H "Content-Type: application/json"

echo.
echo.
echo ====================================
echo   Reload Complete!
echo ====================================
echo.
echo The server has reloaded all partner data from:
echo - partner-survey-new.xlsx
echo - PartnerHeadshots folder
echo.
echo New partners and updated information should now be visible
echo in the application.
echo.
pause
