# Partner Data Reload Utility - PowerShell Version

Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  Partner Data Reload Utility" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

# Check if server is running
try {
    $response = Invoke-WebRequest -Uri "http://localhost:3000" -TimeoutSec 5 -ErrorAction Stop
    Write-Host "Server is running ✓" -ForegroundColor Green
} catch {
    Write-Host "ERROR: Server is not running on localhost:3000" -ForegroundColor Red
    Write-Host "Please start the server first with: npm start" -ForegroundColor Yellow
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host ""
Write-Host "Reloading partner data from spreadsheet..." -ForegroundColor Yellow
Write-Host ""

# Send reload request to server
try {
    $reloadResponse = Invoke-RestMethod -Uri "http://localhost:3000/api/reload" -Method Post -ContentType "application/json" -ErrorAction Stop
    
    Write-Host "====================================" -ForegroundColor Green
    Write-Host "  Reload Complete!" -ForegroundColor Green
    Write-Host "====================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "Result: $($reloadResponse.message)" -ForegroundColor White
    Write-Host "Timestamp: $($reloadResponse.timestamp)" -ForegroundColor Gray
    Write-Host ""
    Write-Host "The server has reloaded all partner data from:" -ForegroundColor Green
    Write-Host "- partner-survey-new.xlsx" -ForegroundColor White
    Write-Host "- PartnerHeadshots folder" -ForegroundColor White
    Write-Host ""
    Write-Host "New partners and updated information should now be visible" -ForegroundColor Green
    Write-Host "in the application." -ForegroundColor Green
    
} catch {
    Write-Host "====================================" -ForegroundColor Red
    Write-Host "  Reload Failed!" -ForegroundColor Red
    Write-Host "====================================" -ForegroundColor Red
    Write-Host ""
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please check:" -ForegroundColor Yellow
    Write-Host "- Server is running properly" -ForegroundColor White
    Write-Host "- partner-survey-new.xlsx file exists and is accessible" -ForegroundColor White
    Write-Host "- No file permissions issues" -ForegroundColor White
}

Write-Host ""
Read-Host "Press Enter to exit"
