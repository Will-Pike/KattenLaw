# Chrome Display Tearing Troubleshooting Guide

## Problem Description
You're experiencing display tearing, pixelation, or "rendering over itself" when using Chrome in fullscreen/kiosk mode. This appears as:
- Screen content appearing to render multiple times on top of itself
- Pixelated or corrupted display in fullscreen mode
- Tearing or stuttering that makes the application impossible to view
- Issue persists across websites, indicating it's Chrome/system-specific

## Root Causes
This is almost always caused by one of these issues:
1. **Graphics driver conflicts** with Chrome's hardware acceleration
2. **GPU hardware acceleration** not compatible with your display setup
3. **V-Sync/frame rate** mismatches between browser and display
4. **Display driver issues** specific to fullscreen rendering
5. **Windows compositor** conflicts with Chrome's rendering engine

## Quick Solutions (Try These First)

### Solution 1: Use Safe Mode Launcher
```bash
# Run this instead of your normal launcher
start-safe-mode.bat
```
This script will test multiple configurations automatically.

### Solution 2: Update Your Normal Launcher
The updated `start-4k-app.ps1` now asks about display issues and automatically applies safe mode flags if you answer "Y".

### Solution 3: Manual Chrome Launch with Safe Flags
```bash
chrome --kiosk --disable-gpu --disable-hardware-acceleration http://localhost:3000
```

## Comprehensive Troubleshooting

### Step 1: Run the Automated Troubleshooter
```bash
# Windows Batch Version
fix-chrome-tearing.bat

# PowerShell Version (More Detailed)
.\fix-chrome-tearing.ps1
```

These scripts will test different Chrome configurations systematically until one works.

### Step 2: Manual Testing (If Automated Doesn't Work)

#### Test A: Disable All GPU Acceleration
```bash
chrome --kiosk --disable-gpu --disable-hardware-acceleration --disable-gpu-compositing --disable-software-rasterizer http://localhost:3000
```

#### Test B: Force Software Rendering
```bash
chrome --kiosk --disable-gpu --enable-software-compositing http://localhost:3000
```

#### Test C: Control Frame Rate
```bash
chrome --kiosk --disable-frame-rate-limit --disable-gpu-vsync --max-gum-fps=60 http://localhost:3000
```

#### Test D: Try Microsoft Edge
```bash
msedge --kiosk --disable-gpu --disable-hardware-acceleration http://localhost:3000
```

### Step 3: System-Level Fixes

#### Update Graphics Drivers
1. Identify your graphics card:
   - Right-click desktop → Display Settings → Advanced Display Settings
   - Or run: `dxdiag` → Display tab
2. Visit manufacturer website:
   - **NVIDIA**: nvidia.com/drivers
   - **AMD**: amd.com/support
   - **Intel**: intel.com/content/www/us/en/support
3. Download and install latest drivers
4. Restart computer

#### Windows Display Settings
1. Right-click desktop → Display Settings
2. Try changing resolution temporarily, then back to original
3. Click "Advanced display settings"
4. If available, disable "Hardware-accelerated GPU scheduling"
5. Set refresh rate to 60Hz if it's higher

#### Chrome Internal Settings
1. Open Chrome and go to: `chrome://flags`
2. Search for and **disable** these flags:
   - "Hardware-accelerated video decode"
   - "GPU rasterization" 
   - "Use ANGLE"
3. Search for and **enable**:
   - "Software compositing fallback"
4. Restart Chrome

### Step 4: Alternative Approaches

#### Use Windowed Mode
```bash
# Launch in maximized window instead of kiosk
chrome --start-maximized --disable-gpu http://localhost:3000
```
Then press F11 to go fullscreen manually.

#### Try Different Browser
Firefox might work better:
```bash
firefox -kiosk http://localhost:3000
```

#### Use Different Chrome Channel
Try Chrome Beta or Chrome Canary which may have fixes for your specific hardware.

## Hardware-Specific Solutions

### Intel Graphics
Often works better with:
```bash
chrome --kiosk --disable-gpu --enable-software-compositing http://localhost:3000
```

### NVIDIA Graphics
Try forcing GPU compositing:
```bash
chrome --kiosk --enable-gpu-compositing --disable-gpu-sandbox --ignore-gpu-blacklist http://localhost:3000
```

### AMD Graphics
Often needs complete GPU disable:
```bash
chrome --kiosk --disable-gpu --disable-hardware-acceleration http://localhost:3000
```

### Older Hardware
Use pure software rendering:
```bash
chrome --kiosk --disable-gpu --disable-gpu-compositing --enable-software-compositing http://localhost:3000
```

## Permanent Solutions

### Option 1: Update Launcher Scripts
The provided `start-safe-mode.bat` gives you multiple launch options. Use the one that works for your system.

### Option 2: Create Custom Shortcut
1. Right-click desktop → New → Shortcut
2. Enter the Chrome command that worked for you
3. Name it "Katten App - Safe Mode"

### Option 3: Modify Existing Scripts
Add the working Chrome flags to your existing launcher scripts.

## If Nothing Works

### Last Resort Options
1. **Different Computer**: Test on another PC to confirm it's hardware-specific
2. **Different Monitor**: Try connecting to a different display
3. **Windows Safe Mode**: Boot Windows in safe mode and test
4. **Clean Chrome Install**: 
   - Uninstall Chrome completely
   - Delete user data folder: `%LOCALAPPDATA%\Google\Chrome`
   - Reinstall fresh Chrome
5. **System Restore**: Restore Windows to a point before the issue started

### Advanced Diagnostics
Run these commands in Command Prompt (as Administrator):
```bash
# Check for system file corruption
sfc /scannow

# Check Windows Update
wuauclt /detectnow

# Reset network stack (sometimes helps with rendering issues)
netsh winsock reset
```

## Prevention for Future
1. Keep graphics drivers updated
2. Don't change Windows display settings while Chrome is running in kiosk mode
3. Consider using the "safe mode" launcher as your default
4. Regular Windows updates help prevent compatibility issues

## Getting Help
If you need further assistance, gather this information:
- Windows version: `winver`
- Graphics card: Check Device Manager → Display Adapters
- Chrome version: `chrome://version`
- Which solution (if any) worked partially
- Screenshots/video of the tearing issue

The automated troubleshooting scripts will collect most of this information for you.
