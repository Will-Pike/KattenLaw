# Katten Partners App Launcher (PowerShell Version)
# This script starts the Node.js server and opens Chrome in fullscreen

Write-Host "Starting Katten Partners Application..." -ForegroundColor Green
Write-Host ""

# Change to the application directory
$AppPath = "c:\Code\KattenLaw"
Set-Location $AppPath

# Check if Node.js is installed
try {
    $nodeVersion = node --version 2>&1
    Write-Host "Node.js version: $nodeVersion" -ForegroundColor Cyan
} catch {
    Write-Host "ERROR: Node.js is not installed or not in PATH" -ForegroundColor Red
    Write-Host "Please install Node.js from https://nodejs.org" -ForegroundColor Yellow
    Read-Host "Press Enter to exit"
    exit 1
}

# Check if package.json exists
if (-not (Test-Path "package.json")) {
    Write-Host "ERROR: package.json not found in current directory" -ForegroundColor Red
    Write-Host "Make sure you're in the correct application folder" -ForegroundColor Yellow
    Read-Host "Press Enter to exit"
    exit 1
}

# Install dependencies if node_modules doesn't exist
if (-not (Test-Path "node_modules")) {
    Write-Host "Installing dependencies..." -ForegroundColor Yellow
    npm install
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERROR: Failed to install dependencies" -ForegroundColor Red
        Read-Host "Press Enter to exit"
        exit 1
    }
    Write-Host ""
}

# Start the server in the background
Write-Host "Starting server on http://localhost:3000..." -ForegroundColor Cyan
$serverProcess = Start-Process -FilePath "node" -ArgumentList "server.js" -WindowStyle Minimized -PassThru

# Wait a moment for the server to start
Start-Sleep -Seconds 3

# Function to test if server is running
function Test-ServerRunning {
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:3000" -TimeoutSec 5 -ErrorAction Stop
        return $true
    } catch {
        return $false
    }
}

# Wait for server to be ready (max 10 seconds)
$maxWait = 10
$waited = 0
while (-not (Test-ServerRunning) -and $waited -lt $maxWait) {
    Write-Host "Waiting for server to start... ($waited/$maxWait)" -ForegroundColor Yellow
    Start-Sleep -Seconds 1
    $waited++
}

if (-not (Test-ServerRunning)) {
    Write-Host "WARNING: Server may not have started properly" -ForegroundColor Yellow
} else {
    Write-Host "Server is running!" -ForegroundColor Green
}

# Try to open Chrome in fullscreen mode
Write-Host "Opening application in browser..." -ForegroundColor Cyan

$browserOpened = $false

# Chrome locations to try
$chromeLocations = @(
    (Get-Command chrome.exe -ErrorAction SilentlyContinue).Source,
    "${env:ProgramFiles}\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
    "${env:LOCALAPPDATA}\Google\Chrome\Application\chrome.exe"
)

foreach ($chromePath in $chromeLocations) {
    if ($chromePath -and (Test-Path $chromePath)) {
        Write-Host "Opening with Chrome..." -ForegroundColor Cyan
        Start-Process -FilePath $chromePath -ArgumentList "--start-fullscreen", "--app=http://localhost:3000"
        $browserOpened = $true
        break
    }
}

# Try Edge if Chrome not found
if (-not $browserOpened) {
    $edgeLocations = @(
        (Get-Command msedge.exe -ErrorAction SilentlyContinue).Source,
        "${env:ProgramFiles}\Microsoft\Edge\Application\msedge.exe",
        "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
    )
    
    foreach ($edgePath in $edgeLocations) {
        if ($edgePath -and (Test-Path $edgePath)) {
            Write-Host "Opening with Edge..." -ForegroundColor Cyan
            Start-Process -FilePath $edgePath -ArgumentList "--start-fullscreen", "--app=http://localhost:3000"
            $browserOpened = $true
            break
        }
    }
}

# Fallback to default browser
if (-not $browserOpened) {
    Write-Host "Opening in default browser..." -ForegroundColor Yellow
    Start-Process "http://localhost:3000"
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Katten Partners App is now running!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Server: http://localhost:3000" -ForegroundColor Cyan
Write-Host "  Browser should open automatically" -ForegroundColor Cyan
Write-Host ""
Write-Host "  To stop the server, close this window" -ForegroundColor Yellow
Write-Host "  or press Ctrl+C" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

# Keep the PowerShell window open and monitor the server
Write-Host "Press any key to stop the server and exit..." -ForegroundColor Magenta
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

# Stop the server gracefully
Write-Host "Stopping server..." -ForegroundColor Yellow
if ($serverProcess -and -not $serverProcess.HasExited) {
    $serverProcess.Kill()
    Write-Host "Server stopped." -ForegroundColor Green
} else {
    # Fallback: kill all node processes (be careful with this)
    Get-Process -Name "node" -ErrorAction SilentlyContinue | Stop-Process -Force
    Write-Host "Server processes terminated." -ForegroundColor Green
}
