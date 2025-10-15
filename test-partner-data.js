const puppeteer = require('puppeteer');

async function testPartnerDataAccess() {
    console.log('🧪 Testing partner data access...');
    
    const browser = await puppeteer.launch({
        headless: false,
        defaultViewport: {
            width: 1080,
            height: 1920
        }
    });

    const page = await browser.newPage();
    
    try {
        // Navigate to the application
        console.log('📡 Navigating to localhost:3000...');
        await page.goto('http://localhost:3000', { 
            waitUntil: 'networkidle2',
            timeout: 30000 
        });

        // Wait for content to load
        console.log('⏳ Waiting for content to load...');
        await page.waitForSelector('.partner-grid', { timeout: 30000 });
        await page.waitForTimeout(5000); // Extra wait for JS to initialize

        // Test different ways to access partner data
        const results = await page.evaluate(() => {
            const result = {
                windowProperties: [],
                partnerCardsCount: 0,
                globalVariables: {},
                firstPartner: null
            };

            // Check window properties
            for (let prop in window) {
                if (prop.toLowerCase().includes('partner')) {
                    result.windowProperties.push(prop);
                    result.globalVariables[prop] = typeof window[prop];
                }
            }

            // Count partner cards
            const cards = document.querySelectorAll('.partner-card');
            result.partnerCardsCount = cards.length;

            // Try to get first partner info
            if (cards.length > 0) {
                const firstCard = cards[0];
                const nameEl = firstCard.querySelector('.partner-name');
                const yearEl = firstCard.querySelector('.partner-year');
                const imageEl = firstCard.querySelector('.partner-image');
                
                result.firstPartner = {
                    name: nameEl ? nameEl.textContent.trim() : 'N/A',
                    year: yearEl ? yearEl.textContent.trim() : 'N/A',
                    imageSrc: imageEl ? imageEl.src : 'N/A',
                    onclick: firstCard.getAttribute('onclick')
                };
            }

            // Check specific global variables
            result.globalVariables.allPartners = window.allPartners ? window.allPartners.length : 'undefined';
            result.globalVariables.partnersData = window.partnersData ? window.partnersData.length : 'undefined';
            result.globalVariables.filteredPartners = window.filteredPartners ? window.filteredPartners.length : 'undefined';

            return result;
        });

        console.log('📊 Test Results:');
        console.log('- Partner cards found:', results.partnerCardsCount);
        console.log('- Window properties with "partner":', results.windowProperties);
        console.log('- Global variables:', results.globalVariables);
        
        if (results.firstPartner) {
            console.log('- First partner:', results.firstPartner.name, results.firstPartner.year);
            console.log('- First partner onclick:', results.firstPartner.onclick);
        }

        // Test opening a modal
        if (results.partnerCardsCount > 0) {
            console.log('🧪 Testing modal opening...');
            
            // Try to click the first partner card
            const modalTest = await page.evaluate(() => {
                const firstCard = document.querySelector('.partner-card');
                if (firstCard) {
                    firstCard.click();
                    return 'Clicked first card';
                }
                return 'No card found to click';
            });
            
            console.log('- Modal test:', modalTest);
            
            // Wait for modal
            try {
                await page.waitForSelector('#partnerModal[style*="block"]', { timeout: 5000 });
                console.log('✅ Modal opened successfully!');
                
                // Close modal
                await page.evaluate(() => {
                    if (typeof window.closeModal === 'function') {
                        window.closeModal();
                    }
                });
                
            } catch (error) {
                console.log('❌ Modal did not open:', error.message);
            }
        }

    } catch (error) {
        console.error('❌ Test failed:', error.message);
    } finally {
        await browser.close();
    }
}

// Run the test
testPartnerDataAccess().catch(console.error);
