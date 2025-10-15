# Partner Modal Screenshot Generator

This tool automatically captures screenshots of each partner modal and generates a professional PDF for client review.

## 🚀 Quick Start

### Option 1: Use the Easy Launcher (Recommended)
1. **Start your server first** using `start-katten-app.bat`
2. **Run the PDF generator**:
   - Double-click `generate-pdf.bat` (Windows batch version)
   - OR double-click `generate-pdf.ps1` (PowerShell version - more features)
3. **Choose your layout**:
   - Option 1: Two modals per page (compact, good overview)
   - Option 2: One modal per page (larger images, more detail)
4. **Wait for completion** - the script will automatically open the output folder

### Option 2: Manual npm Commands
```bash
# Install dependencies (one time only)
npm install

# Generate PDF with 2 modals per page
npm run screenshots-double

# Generate PDF with 1 modal per page  
npm run screenshots-single
```

## 📁 Output

The generator creates:
- **PDF file**: `output/partner-modals-[layout]-[date].pdf`
- **Individual screenshots**: `screenshots/` folder (optional, can be kept or deleted)

## 🎯 Features

### Professional PDF Layout
- **Title page** with generation date and partner count
- **Two layout options**:
  - **2-per-page**: Compact view, good for overview (recommended)
  - **1-per-page**: Large detailed view of each modal
- **Partner numbering** and names for easy reference
- **High-quality screenshots** captured at 1920x1080 resolution

### Smart Screenshot Capture
- **Automatic modal interaction** - clicks each partner card
- **Waits for content loading** - ensures images are fully loaded
- **Modal timeout handling** - automatically closes modals
- **Error recovery** - continues if individual screenshots fail
- **Progress tracking** - shows current partner being processed

### Robust Error Handling
- **Server connectivity check** - verifies app is running
- **Dependency validation** - installs required packages automatically
- **Graceful failure handling** - provides helpful error messages
- **Clean up** - closes browser and cleans temp files

## 🛠️ Technical Details

### Dependencies
- **Puppeteer**: Headless Chrome automation for screenshots
- **PDFKit**: PDF generation and layout
- **Node.js**: Runtime environment

### Process Flow
1. **Initialize**: Launch headless Chrome browser
2. **Load Data**: Navigate to localhost:3000 and extract partner data
3. **Capture Screenshots**: For each partner:
   - Click partner card to open modal
   - Wait for modal and images to load
   - Screenshot the modal content only
   - Close modal and continue
4. **Generate PDF**: Combine screenshots into professional layout
5. **Cleanup**: Close browser and optionally delete individual screenshots

### File Structure
```
KattenLaw/
├── generate-screenshots.js    # Main screenshot generator
├── generate-pdf.bat          # Windows batch launcher
├── generate-pdf.ps1          # PowerShell launcher (recommended)
├── screenshots/              # Individual PNG files (temporary)
└── output/                   # Final PDF files
```

## 🔧 Configuration Options

### Command Line Arguments
- `--one-per-page`: Use single modal per page layout
- `--keep-screenshots`: Keep individual PNG files after PDF generation

### Browser Settings
The script runs Chrome in headless mode by default. To see the browser in action (for debugging), edit `generate-screenshots.js`:
```javascript
headless: false, // Change to true for production
```

## 📋 Troubleshooting

### Common Issues

**"Server not running" error**
- Make sure to start the Katten app first using `start-katten-app.bat`
- Verify you can access http://localhost:3000 in your browser

**"No partner data found" error**  
- Check that partners are loading correctly in the web app
- Ensure the CSV/Excel data files are present and valid

**Screenshots are blank/missing**
- Partner images may be taking too long to load
- Try increasing the wait time in the script
- Check that image files exist in the `PartnerHeadshots` folder

**PDF generation fails**
- Ensure you have write permissions in the output folder
- Check available disk space
- Try running as Administrator

**Puppeteer installation issues**
- On some systems, Puppeteer may need additional setup
- Try: `npm install puppeteer --force`
- Or install Chrome manually and set `PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true`

### Performance Tips

- **Close other applications** to free up memory during generation
- **Use SSD storage** for faster file operations  
- **Wired internet** connection for faster image loading
- **Run during off-peak hours** if server is shared

## 🎨 Customization

### PDF Layout Modifications
Edit the `generatePDF()` method in `generate-screenshots.js` to customize:
- Page margins and spacing
- Image sizes and positioning
- Header/footer content
- Font sizes and styling

### Screenshot Quality
Adjust viewport size and screenshot options:
```javascript
defaultViewport: {
    width: 1920,    // Increase for higher resolution
    height: 1080
}
```

### Modal Wait Times
Increase wait times for slower connections:
```javascript
await this.page.waitForTimeout(2000); // Increase from 2000ms
```

## 📊 Expected Output

For a typical law firm with ~300 partners:
- **Processing time**: 10-15 minutes
- **PDF file size**: 50-100 MB (depending on image quality)
- **Individual screenshots**: ~5-10 MB total
- **Memory usage**: ~500MB-1GB during generation

## 🔄 For Multiple PCs

To run this on your second PC:
1. **Copy the entire KattenLaw folder** to the same location
2. **Install Node.js** if not already installed
3. **Run the setup**: The script will automatically install dependencies
4. **Generate PDFs**: Use the same process as the first PC

The generated PDFs will be identical as long as the partner data is the same.
