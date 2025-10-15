# Generate Partner Modal Screenshots and PDF (PowerShell Version)

Write-Host "========================================" -ForegroundColor Green
Write-Host "  Partner Modal Screenshot Generator" -ForegroundColor Green  
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

# Change to the application directory
$AppPath = "c:\Code\KattenLaw"
Set-Location $AppPath

# Function to test if server is running
function Test-ServerRunning {
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:3000" -TimeoutSec 5 -ErrorAction Stop
        return $true
    } catch {
        return $false
    }
}

# Check if server is running
Write-Host "Checking if server is running..." -ForegroundColor Cyan
if (-not (Test-ServerRunning)) {
    Write-Host ""
    Write-Host "WARNING: Server does not appear to be running on port 3000" -ForegroundColor Yellow
    Write-Host "Please make sure to start the server first using:" -ForegroundColor Yellow
    Write-Host "  start-katten-app.bat" -ForegroundColor White
    Write-Host ""
    $continue = Read-Host "Continue anyway? (y/N)"
    if ($continue -ne 'y' -and $continue -ne 'Y') {
        Write-Host "Exiting..." -ForegroundColor Yellow
        exit 1
    }
    Write-Host ""
}

# Install required packages for screenshot generation
Write-Host "Installing screenshot dependencies..." -ForegroundColor Cyan
try {
    npm install puppeteer pdfkit --save-dev
    if ($LASTEXITCODE -ne 0) {
        throw "npm install failed with exit code $LASTEXITCODE"
    }
    Write-Host "Dependencies installed successfully!" -ForegroundColor Green
} catch {
    Write-Host "ERROR: Failed to install dependencies" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host ""
Write-Host "Choose PDF layout:" -ForegroundColor Yellow
Write-Host "1. Four modals per page (recommended - compact)" -ForegroundColor White
Write-Host "2. Two modals per page (medium size)" -ForegroundColor White
Write-Host "3. One modal per page (large, detailed)" -ForegroundColor White
Write-Host ""

do {
    $choice = Read-Host "Enter your choice (1, 2, or 3)"
} while ($choice -ne "1" -and $choice -ne "2" -and $choice -ne "3")

Write-Host ""
if ($choice -eq "3") {
    Write-Host "Generating PDF with one modal per page..." -ForegroundColor Cyan
    node generate-screenshots.js --one-per-page --keep-screenshots
} elseif ($choice -eq "2") {
    Write-Host "Generating PDF with two modals per page..." -ForegroundColor Cyan  
    node generate-screenshots.js --two-per-page --keep-screenshots
} else {
    Write-Host "Generating PDF with four modals per page..." -ForegroundColor Cyan
    node generate-screenshots.js --four-per-page --keep-screenshots
}

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "  SUCCESS! PDF has been generated" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    
    # Check if output directory exists and show contents
    $outputDir = Join-Path $AppPath "output"
    if (Test-Path $outputDir) {
        $pdfFiles = Get-ChildItem $outputDir -Filter "*.pdf"
        if ($pdfFiles.Count -gt 0) {
            Write-Host "Generated PDF files:" -ForegroundColor Cyan
            foreach ($file in $pdfFiles) {
                Write-Host "  📄 $($file.Name)" -ForegroundColor White
                Write-Host "     Size: $([math]::Round($file.Length / 1MB, 2)) MB" -ForegroundColor Gray
                Write-Host "     Created: $($file.CreationTime)" -ForegroundColor Gray
            }
            Write-Host ""
        }
        
        Write-Host "Opening the output folder..." -ForegroundColor Cyan
        Start-Process $outputDir
    }
    
    Write-Host "Next steps:" -ForegroundColor Yellow
    Write-Host "1. Review the generated PDF" -ForegroundColor White
    Write-Host "2. Send to client for approval" -ForegroundColor White
    Write-Host "3. Make any necessary updates to partner data" -ForegroundColor White
    Write-Host ""
} else {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Red
    Write-Host "  ERROR: PDF generation failed" -ForegroundColor Red
    Write-Host "========================================" -ForegroundColor Red
    Write-Host ""
    Write-Host "Troubleshooting tips:" -ForegroundColor Yellow
    Write-Host "1. Make sure the server is running on localhost:3000" -ForegroundColor White
    Write-Host "2. Verify partner data is loading correctly" -ForegroundColor White
    Write-Host "3. Check that all dependencies are installed" -ForegroundColor White
    Write-Host "4. Try running the server and this script as Administrator" -ForegroundColor White
    Write-Host ""
}

Read-Host "Press Enter to exit"
