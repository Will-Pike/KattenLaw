# Partner Screenshot Generator - 4K
# Optimized for 2160x3840 Display

Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  Partner Screenshot Generator - 4K" -ForegroundColor Cyan  
Write-Host "  Optimized for 2160x3840 Display" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

# Check if server is running
try {
    $response = Invoke-WebRequest -Uri "http://localhost:3000" -TimeoutSec 5 -ErrorAction Stop
    Write-Host "Server is running ✓" -ForegroundColor Green
} catch {
    Write-Host "ERROR: Server is not running on localhost:3000" -ForegroundColor Red
    Write-Host "Please start the server first with: npm start" -ForegroundColor Yellow
    Write-Host "Or use: start-4k-app.ps1" -ForegroundColor Yellow
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host ""
Write-Host "Select PDF layout:" -ForegroundColor Yellow
Write-Host "1. One modal per page (303 pages)" -ForegroundColor White
Write-Host "2. Two modals per page (152 pages)" -ForegroundColor White  
Write-Host "3. Four modals per page (76 pages) - RECOMMENDED for 4K" -ForegroundColor Green
Write-Host ""

$choice = Read-Host "Enter your choice (1-3, default is 3)"
if ([string]::IsNullOrEmpty($choice)) { $choice = "3" }

switch ($choice) {
    "1" { $layout = "--one-per-page" }
    "2" { $layout = "--two-per-page" }
    "3" { $layout = "--four-per-page" }
    default { 
        Write-Host "Invalid choice, using default: Four per page" -ForegroundColor Yellow
        $layout = "--four-per-page" 
    }
}

Write-Host ""
$keep = Read-Host "Do you want to keep individual screenshot files? (Y/N, default is Y)"
if ([string]::IsNullOrEmpty($keep)) { $keep = "Y" }

$keeparg = ""
if ($keep.ToUpper() -eq "Y") { $keeparg = "--keep-screenshots" }

Write-Host ""
Write-Host "Starting 4K screenshot generation with layout: $layout" -ForegroundColor Green
Write-Host ""

# Set environment variable for 4K scaling and run the generator
$env:USE_4K_SCALING = "true"
$args = @($layout, $keeparg, "--4k") | Where-Object { $_ -ne "" }
& node generate-screenshots.js @args

Write-Host ""
Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  Screenshot Generation Complete!" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Check the output folder for:" -ForegroundColor Green
Write-Host "- Multi-page PDF file" -ForegroundColor White
if ($keep.ToUpper() -eq "Y") { Write-Host "- Individual screenshot files" -ForegroundColor White }
Write-Host ""
Write-Host "4K Display Configuration:" -ForegroundColor Cyan
Write-Host "- Resolution: 2160x3840" -ForegroundColor White
Write-Host "- Scale Factor: 2x" -ForegroundColor White  
Write-Host "- Enhanced image quality for high-resolution displays" -ForegroundColor White
Write-Host ""
Read-Host "Press Enter to exit"
