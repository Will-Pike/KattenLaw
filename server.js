const express = require('express');
const fs = require('fs');
const path = require('path');
const csv = require('csv-parser');
const XLSX = require('xlsx');
const cors = require('cors');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.static('.'));

// Store partner data
let partnersData = [];
let lastModified = null;

// Function to check if Excel file has been modified
async function checkAndReloadData() {
    try {
        if (fs.existsSync('partner-survey-new.xlsx')) {
            const stats = fs.statSync('partner-survey-new.xlsx');
            const currentModified = stats.mtime.getTime();
            
            if (lastModified === null || currentModified > lastModified) {
                console.log('📊 Spreadsheet updated, reloading partner data...');
                await loadPartnerData();
                lastModified = currentModified;
                console.log(`✅ Reloaded ${partnersData.length} partners`);
            }
        }
    } catch (error) {
        console.error('Error checking file modification:', error);
    }
}

// Function to parse Excel survey data
function parseExcelSurveyData() {
    const surveyData = [];
    
    if (!fs.existsSync('partner-survey-new.xlsx')) {
        return surveyData;
    }
    
    try {
        const workbook = XLSX.readFile('partner-survey-new.xlsx');
        const sheet = workbook.Sheets[workbook.SheetNames[0]];
        const rawData = XLSX.utils.sheet_to_json(sheet, { header: 1 });
        
        if (rawData.length < 3) return surveyData;
        
        // Row 1 contains the column headers
        const headers = rawData[0];
        // Row 2 contains the actual headers for personal questions
        const personalHeaders = rawData[1];
        

        
        // Find the correct column for "What types of clients do you serve most often?"
        let clientsServeColumnIndex = -1;
        let clientsWantColumnIndex = -1;
        
        for (let col = 0; col < headers.length; col++) {
            try {
                const header = headers[col]?.toString()?.trim()?.toLowerCase();
                if (header && typeof header === 'string' && header.includes('what types of clients do you currently serve most often')) {
                    clientsServeColumnIndex = col;
                }
                if (header && typeof header === 'string' && header.includes('what types of clients would you like to serve more of')) {
                    clientsWantColumnIndex = col;
                }
            } catch (error) {
                // Silently handle header processing errors
            }
        }
        

        
        // Find personal question columns dynamically
        let favoriteMovieColumnIndex = -1;
        let favoriteConcertColumnIndex = -1;
        let favoriteRandomFactColumnIndex = -1;
        let secretTalentColumnIndex = -1;
        let bucketListColumnIndex = -1;
        let actorToBiopicColumnIndex = -1;
        let randomImpulseBuyColumnIndex = -1;
        let karaokeSongColumnIndex = -1;
        
        for (let col = 0; col < headers.length; col++) {
            try {
                const header = headers[col]?.toString()?.trim()?.toLowerCase();
                if (header && typeof header === 'string') {
                    if (header.includes('favorite movie')) {
                        favoriteMovieColumnIndex = col;
                    }
                    if (header.includes('favorite concert')) {
                        favoriteConcertColumnIndex = col;
                    }
                    if (header.includes('favorite random fact')) {
                        favoriteRandomFactColumnIndex = col;
                    }
                    if (header.includes('secret talent')) {
                        secretTalentColumnIndex = col;
                    }
                    if (header.includes('bucket list')) {
                        bucketListColumnIndex = col;
                    }
                    if (header.includes('actor') && header.includes('biopic')) {
                        actorToBiopicColumnIndex = col;
                    }
                    if (header.includes('random impulse buy')) {
                        randomImpulseBuyColumnIndex = col;
                    }
                    if (header.includes('karaoke')) {
                        karaokeSongColumnIndex = col;
                    }
                }
            } catch (error) {
                // Silently handle header processing errors
            }
        }
        

        
        // The Excel structure has individual columns for each office and department
        // We need to scan for actual office and department names in the headers
        const officeOptions = ['Century City', 'Charlotte', 'Chicago', 'Dallas', 'London', 'New York', 'Orange County', 'Shanghai', 'Washington, DC'];
        const departmentOptions = ['Corporate', 'Financial Markets and Funds', 'Insolvency and Restructuring', 
                                  'Intellectual Property', 'Litigation', 'Private Credit', 'Private Wealth', 
                                  'Real Estate', 'Structured Finance', 'Tax and Employee Benefits', 'Legal Administration',
                                  'Banking', 'Employment', 'Environmental', 'Healthcare', 'Immigration', 'Insurance',
                                  'International Trade', 'Mergers & Acquisitions', 'Private Equity', 'Securities',
                                  'Technology', 'Telecommunications', 'Transportation', 'White Collar Defense',
                                  'Conflicts of Interest', 'Compliance', 'Risk Management', 'General Counsel',
                                  'Business Development', 'Operations', 'Finance', 'Practice Management'];
        
        // Dynamically find all office and department columns by scanning headers and data
        const officeColumns = [];
        const departmentColumns = [];
        
        // Check all columns to find where office and department data appears
        for (let col = 0; col < headers.length; col++) {
            const header = headers[col]?.toString().trim().toLowerCase();
            
            // Check if this column contains office data by looking at ALL rows
            let hasOfficeData = false;
            let hasDepartmentData = false;
            
            for (let sampleRow = 1; sampleRow < rawData.length; sampleRow++) {
                const cellValue = rawData[sampleRow]?.[col]?.toString().trim();
                if (cellValue && officeOptions.includes(cellValue)) {
                    hasOfficeData = true;
                }
                if (cellValue && departmentOptions.includes(cellValue)) {
                    hasDepartmentData = true;
                }
                
                // Early exit if we found both types of data
                if (hasOfficeData && hasDepartmentData) {
                    break;
                }
            }
            
            if (hasOfficeData) {
                officeColumns.push(col);
            }
            if (hasDepartmentData) {
                departmentColumns.push(col);
            }
        }
        

        

        
        // Process each data row (starting from row 2, index 1 - skipping only header)
        let processedRows = 0;
        for (let i = 1; i < rawData.length; i++) {
            const row = rawData[i];
            if (!row || !row[0] || !row[1]) continue; // Skip empty rows
            
            processedRows++;
            
            const partner = {
                firstName: row[0]?.toString().trim(),
                lastName: row[1]?.toString().trim(),
                office: '',
                department: '',
                clientsServe: clientsServeColumnIndex >= 0 ? (row[clientsServeColumnIndex]?.toString().trim() || '') : '',
                clientsWant: clientsWantColumnIndex >= 0 ? (row[clientsWantColumnIndex]?.toString().trim() || '') : '',
                favoriteMovie: '',
                favoriteConcert: '',
                favoriteRandomFact: '',
                secretTalent: '',
                bucketList: '',
                actorToBiopic: '',
                randomImpulseBuy: '',
                karaokeGosong: ''
            };
            
            // Extract office by checking all found office columns
            for (const colIndex of officeColumns) {
                if (row[colIndex] && row[colIndex].toString().trim()) {
                    const officeValue = row[colIndex].toString().trim();
                    if (officeOptions.includes(officeValue)) {
                        partner.office = officeValue;
                        break;
                    }
                }
            }
            
            // Extract department by checking all found department columns
            for (const colIndex of departmentColumns) {
                if (row[colIndex] && row[colIndex].toString().trim()) {
                    const deptValue = row[colIndex].toString().trim();
                    if (departmentOptions.includes(deptValue)) {
                        partner.department = deptValue;
                        break;
                    }
                }
            }
            

            
            // Extract personal information using dynamic column mapping
            partner.favoriteMovie = favoriteMovieColumnIndex >= 0 ? (row[favoriteMovieColumnIndex]?.toString().trim() || '') : '';
            partner.favoriteConcert = favoriteConcertColumnIndex >= 0 ? (row[favoriteConcertColumnIndex]?.toString().trim() || '') : '';
            partner.favoriteRandomFact = favoriteRandomFactColumnIndex >= 0 ? (row[favoriteRandomFactColumnIndex]?.toString().trim() || '') : '';
            partner.secretTalent = secretTalentColumnIndex >= 0 ? (row[secretTalentColumnIndex]?.toString().trim() || '') : '';
            partner.bucketList = bucketListColumnIndex >= 0 ? (row[bucketListColumnIndex]?.toString().trim() || '') : '';
            partner.actorToBiopic = actorToBiopicColumnIndex >= 0 ? (row[actorToBiopicColumnIndex]?.toString().trim() || '') : '';
            partner.randomImpulseBuy = randomImpulseBuyColumnIndex >= 0 ? (row[randomImpulseBuyColumnIndex]?.toString().trim() || '') : '';
            partner.karaokeGosong = karaokeSongColumnIndex >= 0 ? (row[karaokeSongColumnIndex]?.toString().trim() || '') : '';
            

            
            surveyData.push(partner);
        }

        console.log(`Loaded ${surveyData.length} partners from Excel survey`);
        return surveyData;
        
    } catch (error) {
        console.error('Error reading Excel file:', error);
        return surveyData;
    }
}

// Function to load and process partner data
async function loadPartnerData() {
    const csvData = [];
    const excelData = [];
    const headshotFiles = [];
    
    try {
        // Read Excel file first (preferred)
        const excelSurveyData = parseExcelSurveyData();
        excelData.push(...excelSurveyData);
        
        // Fallback to CSV file if Excel fails or is empty
        if (excelData.length === 0 && fs.existsSync('partner-survey.csv')) {
            await new Promise((resolve, reject) => {
                fs.createReadStream('partner-survey.csv')
                    .pipe(csv())
                    .on('data', (data) => csvData.push(data))
                    .on('end', resolve)
                    .on('error', reject);
            });
        }
        
        // Read headshot directory
        if (fs.existsSync('PartnerHeadshots')) {
            const files = fs.readdirSync('PartnerHeadshots');
            headshotFiles.push(...files.filter(file => file.endsWith('.jpg')));
        }
        
        // Use Excel data if available, otherwise fall back to CSV data
        const surveyData = excelData.length > 0 ? excelData : csvData;
        
        // Process and combine data
        partnersData = headshotFiles.map(filename => {
            const parts = filename.replace('.jpg', '').split(' - ');
            const year = parts[0];
            const name = parts[1];
            
            // Try to find matching survey data (Excel or CSV)
            let surveyMatch = null;
            
            if (excelData.length > 0) {
                // Match Excel data
                surveyMatch = excelData.find(row => {
                    const excelName = `${row.firstName} ${row.lastName}`.trim();
                    return excelName.toLowerCase() === name.toLowerCase();
                });
            } else {
                // Match CSV data (fallback)
                surveyMatch = csvData.find(row => {
                    const csvName = `${row['First name']} ${row['Last name']}`.trim();
                    return csvName.toLowerCase() === name.toLowerCase();
                });
            }
            
            return {
                id: filename.replace('.jpg', '').replace(/[^a-zA-Z0-9]/g, '_'),
                name: name,
                firstName: surveyMatch ? (surveyMatch.firstName || surveyMatch['First name'] || name.split(' ')[0]) : name.split(' ')[0],
                lastName: surveyMatch ? (surveyMatch.lastName || surveyMatch['Last name'] || name.split(' ').slice(1).join(' ')) : name.split(' ').slice(1).join(' '),
                year: year,
                image: `PartnerHeadshots/${filename}`,
                office: surveyMatch ? (surveyMatch.office || surveyMatch['Office'] || 'Not specified') : 'Not specified',
                practiceGroup: surveyMatch ? (surveyMatch.department || surveyMatch['Practice group'] || 'Not specified') : 'Not specified',
                practice: surveyMatch ? (surveyMatch.clientsServe || surveyMatch['Please provide no more than three short bullet points describing your practice'] || 'Information not available') : 'Information not available',
                clientsWant: surveyMatch ? (surveyMatch.clientsWant || surveyMatch['What types of clients would you like to serve more of?'] || '') : '',
                favoriteMovie: surveyMatch ? (surveyMatch.favoriteMovie || surveyMatch['Favorite movie'] || '') : '',
                favoriteConcert: surveyMatch ? (surveyMatch.favoriteConcert || surveyMatch['Favorite concert'] || '') : '',
                favoriteRandomFact: surveyMatch ? (surveyMatch.favoriteRandomFact || surveyMatch['Favorite random fact'] || '') : '',
                secretTalent: surveyMatch ? (surveyMatch.secretTalent || surveyMatch['Secret talent'] || '') : '',
                bucketList: surveyMatch ? (surveyMatch.bucketList || surveyMatch['Something on your bucket list'] || '') : '',
                actorToBiopic: surveyMatch ? (surveyMatch.actorToBiopic || surveyMatch['Actor to play you in a biopic'] || '') : '',
                randomImpulseBuy: surveyMatch ? (surveyMatch.randomImpulseBuy || surveyMatch['Most random impulse buy'] || '') : '',
                karaokeGosong: surveyMatch ? (surveyMatch.karaokeGosong || surveyMatch['Go-to karaoke song'] || '') : ''
            };
        });
        
        // Sort by year, then by name
        partnersData.sort((a, b) => {
            if (a.year !== b.year) {
                return parseInt(a.year) - parseInt(b.year);
            }
            return a.name.localeCompare(b.name);
        });
        
        console.log(`Loaded ${partnersData.length} partners`);
        console.log(`Excel records: ${excelData.length}`);
        console.log(`CSV records: ${csvData.length}`);
        
        // Update last modified timestamp
        if (fs.existsSync('partner-survey-new.xlsx')) {
            const stats = fs.statSync('partner-survey-new.xlsx');
            lastModified = stats.mtime.getTime();
        }
        
    } catch (error) {
        console.error('Error loading partner data:', error);
    }
}

// API Routes
app.get('/api/partners', async (req, res) => {
    // Check if spreadsheet has been modified and reload if needed
    await checkAndReloadData();
    
    const { search, year } = req.query;
    let filtered = [...partnersData];
    
    if (search) {
        const searchLower = search.toLowerCase();
        filtered = filtered.filter(partner => 
            partner.name.toLowerCase().includes(searchLower) ||
            partner.practiceGroup.toLowerCase().includes(searchLower) ||
            partner.office.toLowerCase().includes(searchLower)
        );
    }
    
    if (year) {
        filtered = filtered.filter(partner => partner.year === year);
    }
    
    res.json(filtered);
});

app.get('/api/partners/:id', async (req, res) => {
    // Check for updates before serving individual partner data
    await checkAndReloadData();
    
    const partner = partnersData.find(p => p.id === req.params.id);
    if (!partner) {
        return res.status(404).json({ error: 'Partner not found' });
    }
    res.json(partner);
});

// Manual reload endpoint
app.post('/api/reload', async (req, res) => {
    try {
        console.log('🔄 Manual reload requested...');
        await loadPartnerData();
        const stats = fs.existsSync('partner-survey-new.xlsx') ? fs.statSync('partner-survey-new.xlsx') : null;
        lastModified = stats ? stats.mtime.getTime() : null;
        
        res.json({ 
            success: true, 
            message: `Successfully reloaded ${partnersData.length} partners`,
            timestamp: new Date().toISOString()
        });
        console.log(`✅ Manual reload complete: ${partnersData.length} partners`);
    } catch (error) {
        console.error('Error during manual reload:', error);
        res.status(500).json({ 
            success: false, 
            error: error.message 
        });
    }
});

app.get('/api/years', (req, res) => {
    const years = [...new Set(partnersData.map(p => p.year))].sort();
    const yearStats = years.map(year => ({
        year,
        count: partnersData.filter(p => p.year === year).length
    }));
    res.json(yearStats);
});

app.get('/api/stats', (req, res) => {
    const years = partnersData.map(p => parseInt(p.year));
    const totalPartners = partnersData.length;
    const minYear = Math.min(...years);
    const maxYear = Math.max(...years);
    const yearSpan = maxYear - minYear + 1;
    const avgPerYear = totalPartners / yearSpan;
    
    const yearCounts = {};
    partnersData.forEach(p => {
        yearCounts[p.year] = (yearCounts[p.year] || 0) + 1;
    });
    
    const counts = Object.values(yearCounts);
    const maxCount = Math.max(...counts);
    const minCount = Math.min(...counts);
    
    const yearsWithMost = Object.keys(yearCounts).filter(year => yearCounts[year] === maxCount);
    const yearsWithLeast = Object.keys(yearCounts).filter(year => yearCounts[year] === minCount);
    
    res.json({
        totalPartners,
        minYear,
        maxYear,
        yearSpan,
        avgPerYear: Math.round(avgPerYear * 10) / 10,
        peakYear: { years: yearsWithMost, count: maxCount },
        leastYear: { years: yearsWithLeast, count: minCount },
        yearCounts
    });
});

// Serve the main app
app.get('/', async (req, res) => {
    // Check for reload parameter
    if (req.query.reload === 'true') {
        console.log('🔄 Reload requested via URL parameter...');
        await checkAndReloadData();
    }
    res.sendFile(path.join(__dirname, 'index.html'));
});

// Error handling middleware
app.use((err, req, res, next) => {
    console.error(err.stack);
    res.status(500).json({ error: 'Something went wrong!' });
});

// 404 handler
app.use((req, res) => {
    res.status(404).json({ error: 'Not found' });
});

// Start server
async function startServer() {
    await loadPartnerData();
    app.listen(PORT, () => {
        console.log(`Server running on http://localhost:${PORT}`);
        console.log(`Partners loaded: ${partnersData.length}`);
    });
}

startServer();
