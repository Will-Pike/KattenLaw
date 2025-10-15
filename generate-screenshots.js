const puppeteer = require('puppeteer');
const fs = require('fs');
const path = require('path');
const PDFDocument = require('pdfkit');

class PartnerModalScreenshotGenerator {
    constructor() {
        this.browser = null;
        this.page = null;
        this.partners = [];
        this.screenshotDir = path.join(__dirname, 'screenshots');
        this.outputDir = path.join(__dirname, 'output');
    }

    async initialize() {
        console.log('🚀 Initializing screenshot generator...');
        
        // Create directories
        if (!fs.existsSync(this.screenshotDir)) {
            fs.mkdirSync(this.screenshotDir, { recursive: true });
        }
        if (!fs.existsSync(this.outputDir)) {
            fs.mkdirSync(this.outputDir, { recursive: true });
        }

        // Launch browser optimized for portrait touchscreen display
        // Detect if we need 4K scaling based on screen resolution
        const use4K = process.env.USE_4K_SCALING === 'true' || process.argv.includes('--4k');
        const viewportWidth = use4K ? 2160 : 1080;
        const viewportHeight = use4K ? 3840 : 1920;
        
        this.browser = await puppeteer.launch({
            headless: false, // Set to true for production
            defaultViewport: {
                width: viewportWidth,  // Portrait width (1080 or 2160)
                height: viewportHeight  // Portrait height (1920 or 3840)
            },
            args: [
                '--no-sandbox',
                '--disable-setuid-sandbox',
                '--disable-dev-shm-usage',
                '--start-fullscreen',
                '--kiosk',
                use4K ? '--force-device-scale-factor=2' : ''
            ].filter(Boolean)
        });

        this.page = await this.browser.newPage();
        
        // Set a reasonable timeout
        this.page.setDefaultTimeout(30000);
        
        console.log('✅ Browser initialized');
    }

    async loadPartnerData() {
        console.log('📊 Loading partner data...');
        
        // Navigate to the application
        await this.page.goto('http://localhost:3000', { 
            waitUntil: 'networkidle2',
            timeout: 30000 
        });

        // Wait for the application to load completely
        await this.page.waitForSelector('.partner-grid', { timeout: 30000 });
        
        // Wait a bit more for JavaScript to initialize
        await this.page.waitForTimeout(3000);
        
        // First, try to get all partners from the API directly
        console.log('🔄 Fetching all partner data from API...');
        try {
            this.partners = await this.page.evaluate(async () => {
                const res = await fetch('/api/partners');
                return await res.json();
            });
            
            if (this.partners && this.partners.length > 0) {
                console.log(`✅ Loaded ${this.partners.length} partners from API`);
                return this.partners;
            }
        } catch (error) {
            console.log('API fetch failed, trying DOM method:', error.message);
        }

        // Fallback: Get all partners by navigating through all pages
        console.log('🔄 Collecting partners from all pages...');
        const allPartners = [];
        let currentPage = 1;
        let hasMorePages = true;

        while (hasMorePages) {
            console.log(`📄 Processing page ${currentPage}...`);
            
            // Get partners from current page
            const pagePartners = await this.page.evaluate(() => {
                const partnerCards = document.querySelectorAll('.partner-card');
                const partners = [];
                
                partnerCards.forEach((card, index) => {
                    const nameElement = card.querySelector('.partner-name');
                    const yearElement = card.querySelector('.partner-year');
                    const imageElement = card.querySelector('.partner-image');
                    const onclickAttr = card.getAttribute('onclick');
                    
                    if (nameElement && yearElement && onclickAttr) {
                        // Extract partner ID from onclick attribute
                        const match = onclickAttr.match(/openModal\('([^']+)'\)/);
                        const partnerId = match ? match[1] : `partner_${index}`;
                        
                        partners.push({
                            id: partnerId,
                            name: nameElement.textContent.trim(),
                            year: yearElement.textContent.replace('Joined ', '').trim(),
                            image: imageElement ? imageElement.src : '',
                            index: index,
                            page: currentPage
                        });
                    }
                });
                
                return partners;
            });

            // Add partners from this page
            allPartners.push(...pagePartners);
            console.log(`   Found ${pagePartners.length} partners on page ${currentPage}`);

            // Check if there's a next page button and if it's enabled
            const hasNext = await this.page.evaluate(() => {
                const nextButton = document.getElementById('nextButton');
                return nextButton && !nextButton.disabled;
            });

            if (hasNext) {
                // Click next page
                await this.page.click('#nextButton');
                await this.page.waitForTimeout(2000); // Wait for page to load
                currentPage++;
            } else {
                hasMorePages = false;
            }
        }

        this.partners = allPartners;

        if (this.partners.length === 0) {
            throw new Error('No partner data found. Make sure the server is running and partners are loaded.');
        }

        console.log(`✅ Loaded ${this.partners.length} partners total from ${currentPage} pages`);
        return this.partners;
    }

    async captureModalScreenshot(partner, index) {
        try {
            console.log(`📸 Capturing screenshot ${index + 1}/${this.partners.length}: ${partner.name} (${partner.year})`);

            // Always use the direct openModal function with partner ID since we have it
            let modalOpened = false;
            
            try {
                await this.page.evaluate((partnerId) => {
                    if (typeof window.openModal === 'function') {
                        window.openModal(partnerId);
                        return true;
                    }
                    return false;
                }, partner.id);
                modalOpened = true;
            } catch (error) {
                console.log(`Failed to open modal directly for ${partner.name}: ${error.message}`);
            }

            if (!modalOpened) {
                throw new Error(`Could not open modal for ${partner.name} (ID: ${partner.id})`);
            }

            // Wait for modal to be visible
            await this.page.waitForSelector('#partnerModal[style*="block"]', { 
                visible: true, 
                timeout: 10000 
            });

            // Wait for images to load
            await this.page.waitForTimeout(3000);

            // Get the modal element
            const modalElement = await this.page.$('.modal-content');
            if (!modalElement) {
                throw new Error(`Modal content not found for ${partner.name}`);
            }

            // Take screenshot of just the modal content
            const screenshotPath = path.join(this.screenshotDir, `${String(index + 1).padStart(3, '0')}_${partner.name.replace(/[^a-zA-Z0-9]/g, '_')}.png`);
            await modalElement.screenshot({
                path: screenshotPath,
                type: 'png'
            });

            // Close the modal
            await this.page.evaluate(() => {
                if (typeof window.closeModal === 'function') {
                    window.closeModal();
                } else {
                    // Try clicking the close button
                    const closeBtn = document.querySelector('.close-btn');
                    if (closeBtn) closeBtn.click();
                }
            });

            // Wait for modal to close
            await this.page.waitForTimeout(1000);

            console.log(`✅ Screenshot saved: ${path.basename(screenshotPath)}`);
            return screenshotPath;

        } catch (error) {
            console.error(`❌ Error capturing screenshot for ${partner.name}:`, error.message);
            
            // Try to close any open modal before continuing
            try {
                await this.page.evaluate(() => {
                    if (typeof window.closeModal === 'function') {
                        window.closeModal();
                    }
                });
                await this.page.waitForTimeout(1000);
            } catch (closeError) {
                // Ignore close errors
            }
            
            return null;
        }
    }

    async captureAllScreenshots() {
        console.log('📸 Starting screenshot capture process...');
        
        const screenshots = [];
        
        for (let i = 0; i < this.partners.length; i++) {
            const partner = this.partners[i];
            const screenshotPath = await this.captureModalScreenshot(partner, i);
            
            if (screenshotPath) {
                screenshots.push({
                    path: screenshotPath,
                    partner: partner
                });
            }

            // Small delay between screenshots
            await this.page.waitForTimeout(500);
        }

        console.log(`✅ Captured ${screenshots.length} screenshots`);
        return screenshots;
    }

    async generatePDF(screenshots, layout = '4-per-page') {
        console.log(`📄 Generating PDF with ${layout} layout...`);
        
        const pdfPath = path.join(this.outputDir, `partner-modals-${layout}-${new Date().toISOString().split('T')[0]}.pdf`);
        const doc = new PDFDocument({
            size: 'A4',
            margin: 30
        });

        doc.pipe(fs.createWriteStream(pdfPath));

        // Add title page
        doc.fontSize(24).text('Katten Partners Directory', { align: 'center' });
        doc.fontSize(16).text('Partner Profile Review', { align: 'center' });
        doc.fontSize(12).text(`Generated on ${new Date().toLocaleDateString()}`, { align: 'center' });
        doc.fontSize(10).text(`Total Partners: ${screenshots.length}`, { align: 'center' });
        doc.fontSize(10).text(`Layout: ${layout}`, { align: 'center' });
        doc.addPage();

        if (layout === '1-per-page') {
            await this.addOnePerPage(doc, screenshots);
        } else if (layout === '2-per-page') {
            await this.addTwoPerPage(doc, screenshots);
        } else {
            await this.addFourPerPage(doc, screenshots);
        }

        doc.end();
        console.log(`✅ PDF generated: ${pdfPath}`);
        return pdfPath;
    }

    async addOnePerPage(doc, screenshots) {
        for (let i = 0; i < screenshots.length; i++) {
            const screenshot = screenshots[i];
            
            if (fs.existsSync(screenshot.path)) {
                // Add partner info at top
                doc.fontSize(14).text(`${i + 1}. ${screenshot.partner.name} (${screenshot.partner.year})`, { align: 'center' });
                doc.moveDown(0.5);
                
                // Add image - scale to fit page width while maintaining aspect ratio
                const pageWidth = doc.page.width - 60; // Account for margins
                doc.image(screenshot.path, {
                    fit: [pageWidth, doc.page.height - 150], // Leave space for text
                    align: 'center'
                });
                
                if (i < screenshots.length - 1) {
                    doc.addPage();
                }
            }
        }
    }

    async addTwoPerPage(doc, screenshots) {
        const pageWidth = doc.page.width - 60; // Account for margins
        const imageWidth = (pageWidth - 20) / 2; // Two images with gap
        const imageHeight = 300; // Fixed height for consistency
        
        for (let i = 0; i < screenshots.length; i += 2) {
            const leftScreenshot = screenshots[i];
            const rightScreenshot = screenshots[i + 1];
            
            // Left image
            if (leftScreenshot && fs.existsSync(leftScreenshot.path)) {
                doc.fontSize(10).text(`${i + 1}. ${leftScreenshot.partner.name} (${leftScreenshot.partner.year})`, 30, doc.y);
                doc.image(leftScreenshot.path, 30, doc.y + 15, {
                    fit: [imageWidth, imageHeight]
                });
            }
            
            // Right image
            if (rightScreenshot && fs.existsSync(rightScreenshot.path)) {
                const rightX = 30 + imageWidth + 20;
                doc.fontSize(10).text(`${i + 2}. ${rightScreenshot.partner.name} (${rightScreenshot.partner.year})`, rightX, 30 + 15);
                doc.image(rightScreenshot.path, rightX, 30 + 15 + 15, {
                    fit: [imageWidth, imageHeight]
                });
            }
            
            // Add new page if not the last pair
            if (i + 2 < screenshots.length) {
                doc.addPage();
            }
        }
    }

    async addFourPerPage(doc, screenshots) {
        const pageWidth = doc.page.width - 60; // Account for margins
        const pageHeight = doc.page.height - 100; // Account for margins and title
        const imageWidth = (pageWidth - 30) / 2; // Two columns with gaps
        const imageHeight = (pageHeight - 60) / 2; // Two rows with gaps
        
        for (let i = 0; i < screenshots.length; i += 4) {
            const topLeftScreenshot = screenshots[i];
            const topRightScreenshot = screenshots[i + 1];
            const bottomLeftScreenshot = screenshots[i + 2];
            const bottomRightScreenshot = screenshots[i + 3];
            
            const startY = 50; // Starting Y position
            const rightX = 30 + imageWidth + 15; // X position for right column
            const bottomY = startY + imageHeight + 30; // Y position for bottom row
            
            // Top Left
            if (topLeftScreenshot && fs.existsSync(topLeftScreenshot.path)) {
                doc.fontSize(9).text(`${i + 1}. ${topLeftScreenshot.partner.name} (${topLeftScreenshot.partner.year})`, 30, startY);
                doc.image(topLeftScreenshot.path, 30, startY + 12, {
                    fit: [imageWidth, imageHeight]
                });
            }
            
            // Top Right
            if (topRightScreenshot && fs.existsSync(topRightScreenshot.path)) {
                doc.fontSize(9).text(`${i + 2}. ${topRightScreenshot.partner.name} (${topRightScreenshot.partner.year})`, rightX, startY);
                doc.image(topRightScreenshot.path, rightX, startY + 12, {
                    fit: [imageWidth, imageHeight]
                });
            }
            
            // Bottom Left
            if (bottomLeftScreenshot && fs.existsSync(bottomLeftScreenshot.path)) {
                doc.fontSize(9).text(`${i + 3}. ${bottomLeftScreenshot.partner.name} (${bottomLeftScreenshot.partner.year})`, 30, bottomY);
                doc.image(bottomLeftScreenshot.path, 30, bottomY + 12, {
                    fit: [imageWidth, imageHeight]
                });
            }
            
            // Bottom Right
            if (bottomRightScreenshot && fs.existsSync(bottomRightScreenshot.path)) {
                doc.fontSize(9).text(`${i + 4}. ${bottomRightScreenshot.partner.name} (${bottomRightScreenshot.partner.year})`, rightX, bottomY);
                doc.image(bottomRightScreenshot.path, rightX, bottomY + 12, {
                    fit: [imageWidth, imageHeight]
                });
            }
            
            // Add new page if not the last group
            if (i + 4 < screenshots.length) {
                doc.addPage();
            }
        }
    }

    async cleanup() {
        if (this.browser) {
            await this.browser.close();
            console.log('🧹 Browser closed');
        }
    }

    async generateScreenshotsAndPDF(options = {}) {
        const { 
            layout = '2-per-page', // '1-per-page' or '2-per-page'
            keepScreenshots = false 
        } = options;

        try {
            await this.initialize();
            await this.loadPartnerData();
            const screenshots = await this.captureAllScreenshots();
            
            if (screenshots.length === 0) {
                throw new Error('No screenshots were captured');
            }

            const pdfPath = await this.generatePDF(screenshots, layout);
            
            // Optionally clean up individual screenshots
            if (!keepScreenshots) {
                console.log('🧹 Cleaning up individual screenshots...');
                screenshots.forEach(screenshot => {
                    if (fs.existsSync(screenshot.path)) {
                        fs.unlinkSync(screenshot.path);
                    }
                });
                console.log('✅ Screenshots cleaned up');
            }

            return pdfPath;

        } finally {
            await this.cleanup();
        }
    }
}

// CLI usage
async function main() {
    const args = process.argv.slice(2);
    let layout = '4-per-page'; // Default to 4-per-page for better space usage
    
    if (args.includes('--one-per-page')) {
        layout = '1-per-page';
    } else if (args.includes('--two-per-page')) {
        layout = '2-per-page';
    } else if (args.includes('--four-per-page')) {
        layout = '4-per-page';
    }
    
    const keepScreenshots = args.includes('--keep-screenshots');
    
    console.log('🎯 Starting Partner Modal Screenshot Generator');
    console.log(`📋 Layout: ${layout}`);
    console.log(`💾 Keep screenshots: ${keepScreenshots ? 'Yes' : 'No'}`);
    console.log('');

    const generator = new PartnerModalScreenshotGenerator();
    
    try {
        const pdfPath = await generator.generateScreenshotsAndPDF({
            layout,
            keepScreenshots
        });
        
        console.log('');
        console.log('🎉 SUCCESS!');
        console.log(`📄 PDF generated: ${pdfPath}`);
        console.log('');
        console.log('Next steps:');
        console.log('1. Review the generated PDF');
        console.log('2. Send to client for approval');
        console.log('3. Make any necessary updates to partner data');
        
    } catch (error) {
        console.error('');
        console.error('❌ ERROR:', error.message);
        console.error('');
        console.error('Troubleshooting:');
        console.error('1. Make sure the server is running on localhost:3000');
        console.error('2. Verify partner data is loading correctly');
        console.error('3. Check that all dependencies are installed');
        process.exit(1);
    }
}

// Export for programmatic use
module.exports = PartnerModalScreenshotGenerator;

// Run if called directly
if (require.main === module) {
    main();
}
