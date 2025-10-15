# Desktop Shortcut Setup for Katten Partners App

This folder contains scripts to easily launch the Katten Partners application with desktop shortcuts that start the server and open the browser in fullscreen mode.

## Quick Setup

1. **Run the shortcut creator**: Double-click `create-desktop-shortcut.vbs`
   - This will create two desktop shortcuts for you
   - Use either shortcut to launch the application

## Files Created

### Launch Scripts
- **`start-katten-app.bat`** - Windows batch file version (simpler, more compatible)
- **`start-katten-app.ps1`** - PowerShell version (more robust error handling)

### Shortcut Creator
- **`create-desktop-shortcut.vbs`** - Creates desktop shortcuts pointing to the launch scripts

## What the Shortcuts Do

1. **Check Prerequisites**: Verify Node.js is installed
2. **Install Dependencies**: Run `npm install` if needed (first time only)
3. **Start Server**: Launch the Node.js server on localhost:3000
4. **Open Browser**: Automatically open Chrome or Edge in fullscreen mode
5. **Wait for User**: Keep running until you press a key to stop

## Browser Priority
The scripts will try to open browsers in this order:
1. Google Chrome (fullscreen app mode)
2. Microsoft Edge (fullscreen app mode)  
3. Default system browser (regular window)

## For Multiple PCs

To set this up on a second PC:
1. Copy the entire `KattenLaw` folder to the same location (`c:\Code\KattenLaw`)
2. Run `create-desktop-shortcut.vbs` to create shortcuts
3. Make sure Node.js is installed on the second PC

## Alternative Setup for Different Paths

If you need to install the app in a different location on the second PC:
1. Edit the paths in `start-katten-app.bat` and `start-katten-app.ps1`
2. Change the line `cd /d "c:\Code\KattenLaw"` to your new path
3. Edit `create-desktop-shortcut.vbs` and update all the paths
4. Run the shortcut creator

## Troubleshooting

- **Node.js not found**: Install Node.js from https://nodejs.org
- **Browser doesn't open fullscreen**: The script will fall back to regular browser mode
- **Server doesn't start**: Check if port 3000 is already in use
- **Permission errors with PowerShell**: Right-click and "Run as Administrator"

## Manual Launch

You can also run the application manually:
```cmd
cd c:\Code\KattenLaw
npm install
node server.js
```
Then open http://localhost:3000 in your browser.
