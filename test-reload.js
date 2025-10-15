// Simple test script to reload partner data
const fetch = require('node:fetch');

async function testReload() {
    try {
        console.log('🔄 Testing reload functionality...');
        const response = await fetch('http://localhost:3000/api/reload', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            }
        });
        
        const result = await response.json();
        console.log('✅ Reload result:', result);
        
        // Also test getting partner data to see if Dawn Canty appears
        console.log('\n🔍 Checking for Dawn Canty...');
        const partnersResponse = await fetch('http://localhost:3000/api/partners');
        const partners = await partnersResponse.json();
        
        const dawnCanty = partners.find(p => p.name.includes('Dawn Canty'));
        if (dawnCanty) {
            console.log('✅ Found Dawn Canty:', dawnCanty);
        } else {
            console.log('❌ Dawn Canty not found in partner data');
            console.log(`📊 Total partners loaded: ${partners.length}`);
        }
        
    } catch (error) {
        console.error('❌ Error:', error.message);
    }
}

testReload();
