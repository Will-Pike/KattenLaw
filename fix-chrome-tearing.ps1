# Chrome Display Tearing Troubleshooter
# PowerShell version with enhanced diagnostics

Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  Chrome Fullscreen Troubleshooter" -ForegroundColor Cyan
Write-Host "  Fixing Display Tearing Issues" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

# Check if server is running
try {
    $response = Invoke-WebRequest -Uri "http://localhost:3000" -TimeoutSec 3 -ErrorAction Stop
    Write-Host "Server is running ✓" -ForegroundColor Green
} catch {
    Write-Host "Starting server..." -ForegroundColor Yellow
    Start-Process -FilePath "npm" -ArgumentList "start" -WindowStyle Hidden
    Start-Sleep -Seconds 3
    Write-Host "Server started ✓" -ForegroundColor Green
}

Write-Host ""
Write-Host "This script will test different Chrome configurations to fix display tearing." -ForegroundColor Yellow
Write-Host "We'll test each configuration one by one until we find what works." -ForegroundColor Yellow
Write-Host ""

# Test 1: Disable Hardware Acceleration
Write-Host "===== TEST 1: DISABLE HARDWARE ACCELERATION =====" -ForegroundColor Cyan
Write-Host "This is the most common fix for display tearing issues." -ForegroundColor White
Write-Host ""
$continue = Read-Host "Press Enter to test (then close Chrome and return here)"

$chromeArgs = @("--kiosk", "--disable-gpu", "--disable-hardware-acceleration", "--disable-software-rasterizer", "http://localhost:3000")
Start-Process -FilePath "chrome" -ArgumentList $chromeArgs -ErrorAction SilentlyContinue

Write-Host ""
$test1 = Read-Host "Did this fix the tearing? (Y/N)"

if ($test1.ToUpper() -eq "Y") {
    Write-Host ""
    Write-Host "SUCCESS: Hardware acceleration was the issue!" -ForegroundColor Green
    Write-Host "Use this command going forward:" -ForegroundColor Yellow
    Write-Host "chrome --kiosk --disable-gpu --disable-hardware-acceleration http://localhost:3000" -ForegroundColor White
    Read-Host "Press Enter to exit"
    exit 0
}

# Test 2: Force GPU Compositing
Write-Host ""
Write-Host "===== TEST 2: FORCE GPU COMPOSITING =====" -ForegroundColor Cyan
Write-Host "Sometimes forcing specific GPU settings helps." -ForegroundColor White
Write-Host ""
$continue = Read-Host "Press Enter to test (then close Chrome and return here)"

$chromeArgs = @("--kiosk", "--enable-gpu-compositing", "--disable-gpu-sandbox", "--ignore-gpu-blacklist", "http://localhost:3000")
Start-Process -FilePath "chrome" -ArgumentList $chromeArgs -ErrorAction SilentlyContinue

Write-Host ""
$test2 = Read-Host "Did this fix the tearing? (Y/N)"

if ($test2.ToUpper() -eq "Y") {
    Write-Host ""
    Write-Host "SUCCESS: GPU compositing flags fixed the issue!" -ForegroundColor Green
    Write-Host "Use this command going forward:" -ForegroundColor Yellow
    Write-Host "chrome --kiosk --enable-gpu-compositing --disable-gpu-sandbox --ignore-gpu-blacklist http://localhost:3000" -ForegroundColor White
    Read-Host "Press Enter to exit"
    exit 0
}

# Test 3: V-Sync and Frame Rate
Write-Host ""
Write-Host "===== TEST 3: V-SYNC AND FRAME RATE CONTROL =====" -ForegroundColor Cyan
Write-Host "Controlling frame rate and V-Sync can eliminate tearing." -ForegroundColor White
Write-Host ""
$continue = Read-Host "Press Enter to test (then close Chrome and return here)"

$chromeArgs = @("--kiosk", "--disable-frame-rate-limit", "--disable-gpu-vsync", "--max-gum-fps=60", "http://localhost:3000")
Start-Process -FilePath "chrome" -ArgumentList $chromeArgs -ErrorAction SilentlyContinue

Write-Host ""
$test3 = Read-Host "Did this fix the tearing? (Y/N)"

if ($test3.ToUpper() -eq "Y") {
    Write-Host ""
    Write-Host "SUCCESS: V-Sync/frame rate settings fixed the issue!" -ForegroundColor Green
    Write-Host "Use this command going forward:" -ForegroundColor Yellow
    Write-Host "chrome --kiosk --disable-frame-rate-limit --disable-gpu-vsync --max-gum-fps=60 http://localhost:3000" -ForegroundColor White
    Read-Host "Press Enter to exit"
    exit 0
}

# Test 4: Software Rendering Only
Write-Host ""
Write-Host "===== TEST 4: SOFTWARE RENDERING ONLY =====" -ForegroundColor Cyan
Write-Host "Pure CPU rendering - slower but often fixes display issues." -ForegroundColor White
Write-Host ""
$continue = Read-Host "Press Enter to test (then close Chrome and return here)"

$chromeArgs = @("--kiosk", "--disable-gpu", "--disable-gpu-compositing", "--enable-software-compositing", "http://localhost:3000")
Start-Process -FilePath "chrome" -ArgumentList $chromeArgs -ErrorAction SilentlyContinue

Write-Host ""
$test4 = Read-Host "Did this fix the tearing? (Y/N)"

if ($test4.ToUpper() -eq "Y") {
    Write-Host ""
    Write-Host "SUCCESS: Software rendering fixed the issue!" -ForegroundColor Green
    Write-Host "Use this command going forward:" -ForegroundColor Yellow
    Write-Host "chrome --kiosk --disable-gpu --disable-gpu-compositing --enable-software-compositing http://localhost:3000" -ForegroundColor White
    Read-Host "Press Enter to exit"
    exit 0
}

# Test 5: Microsoft Edge Alternative
Write-Host ""
Write-Host "===== TEST 5: MICROSOFT EDGE ALTERNATIVE =====" -ForegroundColor Cyan
Write-Host "Edge sometimes handles display issues better than Chrome." -ForegroundColor White
Write-Host ""
$continue = Read-Host "Press Enter to test Edge instead of Chrome"

$edgePaths = @(
    (Get-Command msedge -ErrorAction SilentlyContinue).Source,
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
    "${env:ProgramFiles}\Microsoft\Edge\Application\msedge.exe"
)

$edgeFound = $false
foreach ($edgePath in $edgePaths) {
    if ($edgePath -and (Test-Path $edgePath)) {
        $edgeArgs = @("--kiosk", "--disable-gpu", "--disable-hardware-acceleration", "http://localhost:3000")
        Start-Process -FilePath $edgePath -ArgumentList $edgeArgs
        $edgeFound = $true
        break
    }
}

if (-not $edgeFound) {
    Write-Host "Edge not found, skipping this test" -ForegroundColor Yellow
} else {
    Write-Host ""
    $test5 = Read-Host "Did Edge work better than Chrome? (Y/N)"
    
    if ($test5.ToUpper() -eq "Y") {
        Write-Host ""
        Write-Host "SUCCESS: Microsoft Edge works better for your system!" -ForegroundColor Green
        Write-Host "Use Edge going forward instead of Chrome." -ForegroundColor Yellow
        Read-Host "Press Enter to exit"
        exit 0
    }
}

# Final recommendations
Write-Host ""
Write-Host "====================================" -ForegroundColor Red
Write-Host "  ADDITIONAL TROUBLESHOOTING STEPS" -ForegroundColor Red
Write-Host "====================================" -ForegroundColor Red
Write-Host ""
Write-Host "If none of the above worked, try these system-level fixes:" -ForegroundColor Yellow
Write-Host ""

Write-Host "1. UPDATE GRAPHICS DRIVERS:" -ForegroundColor Cyan
Write-Host "   - Visit your graphics card manufacturer's website" -ForegroundColor White
Write-Host "   - Download latest drivers for your specific GPU" -ForegroundColor White
Write-Host "   - Restart after installation" -ForegroundColor White
Write-Host ""

Write-Host "2. WINDOWS DISPLAY SETTINGS:" -ForegroundColor Cyan
Write-Host "   - Right-click desktop > Display Settings" -ForegroundColor White
Write-Host "   - Try different resolution temporarily" -ForegroundColor White
Write-Host "   - Check 'Advanced display settings'" -ForegroundColor White
Write-Host "   - Disable 'Hardware-accelerated GPU scheduling' if available" -ForegroundColor White
Write-Host ""

Write-Host "3. CHROME FLAGS (Advanced):" -ForegroundColor Cyan
Write-Host "   - Type: chrome://flags in address bar" -ForegroundColor White
Write-Host "   - Search for and disable: 'Hardware-accelerated video decode'" -ForegroundColor White
Write-Host "   - Search for and disable: 'GPU rasterization'" -ForegroundColor White
Write-Host "   - Restart Chrome" -ForegroundColor White
Write-Host ""

Write-Host "4. SYSTEM COMPATIBILITY:" -ForegroundColor Cyan
Write-Host "   - Check Windows Update for system updates" -ForegroundColor White
Write-Host "   - Run: sfc /scannow in admin command prompt" -ForegroundColor White
Write-Host "   - Consider testing on different monitor if available" -ForegroundColor White
Write-Host ""

Write-Host "5. ALTERNATIVE APPROACH:" -ForegroundColor Cyan
Write-Host "   - Use windowed mode instead of fullscreen" -ForegroundColor White
Write-Host "   - Use F11 to go fullscreen after page loads" -ForegroundColor White
Write-Host "   - Consider different browser (Firefox, Edge)" -ForegroundColor White
Write-Host ""

# System Information
Write-Host "SYSTEM INFORMATION FOR SUPPORT:" -ForegroundColor Magenta
Write-Host "Windows Version: $((Get-CimInstance Win32_OperatingSystem).Caption)" -ForegroundColor Gray
try {
    $gpu = Get-CimInstance Win32_VideoController | Select-Object -First 1
    Write-Host "Graphics Card: $($gpu.Name)" -ForegroundColor Gray
    Write-Host "Driver Version: $($gpu.DriverVersion)" -ForegroundColor Gray
} catch {
    Write-Host "Graphics Card: Unable to detect" -ForegroundColor Gray
}
Write-Host ""

Read-Host "Press Enter to exit"
