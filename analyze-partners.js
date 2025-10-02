const fs = require('fs');
const path = require('path');

// Read the headshots directory
const headshotsDir = './PartnerHeadshots';
const files = fs.readdirSync(headshotsDir);

// Count partners by year
const partnersByYear = {};
let totalPartners = 0;

files.forEach(file => {
    if (file.endsWith('.jpg')) {
        // Extract year from filename (e.g., "1976 - Floyd Mandell.jpg" -> "1976")
        const year = file.split(' - ')[0];
        if (partnersByYear[year]) {
            partnersByYear[year]++;
        } else {
            partnersByYear[year] = 1;
        }
        totalPartners++;
    }
});

// Sort years for better display
const sortedYears = Object.keys(partnersByYear).sort();

console.log('Partners by Year of Joining:');
console.log('===========================');
sortedYears.forEach(year => {
    console.log(`${year}: ${partnersByYear[year]} partner${partnersByYear[year] > 1 ? 's' : ''}`);
});

console.log(`\nTotal Partners: ${totalPartners}`);

// Show summary statistics
const years = sortedYears.map(y => parseInt(y));
const minYear = Math.min(...years);
const maxYear = Math.max(...years);
const yearSpan = maxYear - minYear + 1;

console.log(`\nSummary Statistics:`);
console.log(`Earliest joining year: ${minYear}`);
console.log(`Latest joining year: ${maxYear}`);
console.log(`Year span: ${yearSpan} years`);
console.log(`Average partners per year: ${(totalPartners / yearSpan).toFixed(1)}`);

// Find years with most/least partners
const counts = Object.values(partnersByYear).map(c => parseInt(c));
const maxCount = Math.max(...counts);
const minCount = Math.min(...counts);

const yearsWithMost = sortedYears.filter(year => partnersByYear[year] === maxCount);
const yearsWithLeast = sortedYears.filter(year => partnersByYear[year] === minCount);

console.log(`\nYear(s) with most partners (${maxCount}): ${yearsWithMost.join(', ')}`);
console.log(`Year(s) with least partners (${minCount}): ${yearsWithLeast.join(', ')}`);
