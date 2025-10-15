# Katten Partner Directory - 4K Display Launcher
# Starting for 2160x3840 Display

Write-Host "=========Write-Host "Display Configuration:" -ForegroundColor Cyan
Write-Host "- Target Resolution: 2160x3840" -ForegroundColor White
Write-Host "- Scale Factor: 2x" -ForegroundColor White  
Write-Host "- Browser: Fullscreen/Kiosk mode" -ForegroundColor White
Write-Host "- Safe Mode: Enabled (prevents display tearing)" -ForegroundColor White=======================" -ForegroundColor Cyan
Write-Host "  Katten Partner Directory - 4K" -ForegroundColor Cyan
Write-Host "  Starting for 2160x3840 Display" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

# Check if Node.js is installed
try {
    $nodeVersion = node --version 2>$null
    Write-Host "Node.js version: $nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "ERROR: Node.js is not installed or not in PATH" -ForegroundColor Red
    Write-Host "Please install Node.js from https://nodejs.org/" -ForegroundColor Yellow
    Read-Host "Press Enter to exit"
    exit 1
}

# Check if npm packages are installed
if (-not (Test-Path "node_modules")) {
    Write-Host "Installing npm packages..." -ForegroundColor Yellow
    npm install
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERROR: Failed to install npm packages" -ForegroundColor Red
        Read-Host "Press Enter to exit"
        exit 1
    }
    Write-Host ""
}

Write-Host "Starting server for 4K display..." -ForegroundColor Green
Write-Host ""
Write-Host "Server will start on: http://localhost:3000" -ForegroundColor Cyan
Write-Host "Optimized for: 2160x3840 resolution" -ForegroundColor Cyan
Write-Host ""

# Start the server
Start-Process -FilePath "npm" -ArgumentList "start" -WindowStyle Hidden

# Wait for server to start
Start-Sleep -Seconds 3

# Launch browser in fullscreen mode
Write-Host "Launching browser in fullscreen mode..." -ForegroundColor Green

$launched = $false

# Use safe mode flags automatically to prevent display tearing
Write-Host "Using safe mode flags to prevent display tearing..." -ForegroundColor Yellow
$chromeFlags = @("--kiosk", "--disable-gpu", "--disable-hardware-acceleration", "--force-device-scale-factor=2")

# Try Chrome first
$chromePaths = @(
    (Get-Command chrome -ErrorAction SilentlyContinue).Source,
    "${env:ProgramFiles}\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe"
)

foreach ($chromePath in $chromePaths) {
    if ($chromePath -and (Test-Path $chromePath)) {
        $chromeArgs = $chromeFlags + "http://localhost:3000"
        Start-Process -FilePath $chromePath -ArgumentList $chromeArgs
        $launched = $true
        break
    }
}

# Try Microsoft Edge if Chrome wasn't found
if (-not $launched) {
    $edgePaths = @(
        (Get-Command msedge -ErrorAction SilentlyContinue).Source,
        "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
        "${env:ProgramFiles}\Microsoft\Edge\Application\msedge.exe"
    )
    
    # Set Edge arguments with safe mode flags
    $edgeFlags = @("--kiosk", "--disable-gpu", "--disable-hardware-acceleration", "--force-device-scale-factor=2")
    
    foreach ($edgePath in $edgePaths) {
        if ($edgePath -and (Test-Path $edgePath)) {
            $edgeArgs = $edgeFlags + "http://localhost:3000"
            Start-Process -FilePath $edgePath -ArgumentList $edgeArgs
            $launched = $true
            break
        }
    }
}

# Fallback to default browser
if (-not $launched) {
    Write-Host "No Chrome or Edge found, using default browser..." -ForegroundColor Yellow
    Start-Process "http://localhost:3000"
}

Write-Host ""
Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  Application Started Successfully!" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "The Katten Partner Directory is now running optimized for 4K displays" -ForegroundColor Green
Write-Host ""
Write-Host "To stop the server:" -ForegroundColor Yellow
Write-Host "1. Close this window OR" -ForegroundColor Yellow
Write-Host "2. Press Ctrl+C in this window" -ForegroundColor Yellow
Write-Host ""
Write-Host "Display Configuration:" -ForegroundColor Cyan
Write-Host "- Target Resolution: 2160x3840" -ForegroundColor White
Write-Host "- Scaling Factor: 2x" -ForegroundColor White
Write-Host "- Browser: Fullscreen/Kiosk mode" -ForegroundColor White
Write-Host ""
Read-Host "Press Enter to continue (leave this window open to keep server running)"
