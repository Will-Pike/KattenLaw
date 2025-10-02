# Katten Partners Directory - Touchscreen Web App

A responsive web application designed for touchscreen displays (portrait 1080x1920) to showcase law firm partners with their headshots and information.

## Features

- **Touch-Friendly Interface**: Optimized for touchscreen interaction
- **Portrait Layout**: Designed for 1080x1920 touchscreen displays
- **Partner Grid**: Clean grid layout displaying partner headshots
- **Interactive Details**: Touch a partner's photo to view detailed information
- **Search & Filter**: Search by name and filter by joining year
- **Real-time Data**: Partners loaded from CSV file and image directory
- **Responsive Design**: Works on various screen sizes

## Partner Statistics

- **Total Partners**: 303
- **Year Range**: 1976 - 2025 (50 years)
- **Peak Year**: 2018 (33 partners joined)
- **Average**: 6.1 partners per year

### Partners by Decade:
- **1970s-1980s**: 1-6 partners per year (gradual growth)
- **1990s**: 1-7 partners per year (steady expansion)
- **2000s**: 2-15 partners per year (accelerating growth)
- **2010s**: 5-33 partners per year (major expansion)
- **2020s**: 7-16 partners per year (continued strong growth)

## Technical Stack

- **Frontend**: HTML5, CSS3, Vanilla JavaScript
- **Backend**: Node.js with Express
- **Data Processing**: CSV parsing for partner information
- **Image Handling**: Automatic image loading with fallbacks
- **API**: RESTful endpoints for partner data

## Installation & Setup

1. **Prerequisites**: Node.js (v14 or higher)

2. **Install Dependencies**:
   ```bash
   npm install
   ```

3. **Start the Server**:
   ```bash
   npm start
   ```

4. **Access the App**: Open http://localhost:3000 in your browser

## File Structure

```
├── index.html              # Main application interface
├── server.js              # Node.js server with API endpoints
├── package.json           # Node.js dependencies
├── partner-survey.csv     # Partner information data
├── PartnerHeadshots/      # Directory containing partner photos
│   ├── 1976 - Floyd Mandell.jpg
│   ├── 1979 - Bonita Stone.jpg
│   └── ... (303 total images)
└── analyze-partners.js    # Data analysis script
```

## API Endpoints

- `GET /api/partners` - Get all partners (with optional search/filter)
- `GET /api/partners/:id` - Get specific partner details
- `GET /api/years` - Get year statistics with partner counts
- `GET /api/stats` - Get comprehensive statistics

## Data Sources

1. **Partner Images**: PartnerHeadshots directory
   - Format: "YYYY - First Last.jpg"
   - Automatic year extraction from filename

2. **Partner Information**: partner-survey.csv
   - Office location
   - Practice group
   - Practice description
   - Personal interests and fun facts

## Features for Touchscreen Use

- **Large Touch Targets**: Partner cards optimized for finger navigation
- **Smooth Animations**: Hover and touch feedback effects
- **Modal Interface**: Full-screen partner details with large close button
- **Portrait Optimization**: 4-column grid for 1080px width screens
- **Gesture Support**: Touch to open, tap outside to close

## Customization

### Modifying the Layout
- Edit CSS in `index.html` for visual changes
- Adjust grid columns in media queries for different screen sizes
- Modify color scheme in CSS variables

### Adding Data Fields
- Update CSV file with new columns
- Modify `server.js` to parse new fields
- Update modal template in `index.html` to display new information

### Performance Optimization
- Images are lazy-loaded with fallback placeholders
- API responses are cached for better performance
- Responsive images could be added for different screen sizes

## Browser Compatibility

- Modern browsers (Chrome, Firefox, Safari, Edge)
- Touch-enabled devices
- Responsive design for various screen sizes
- Progressive enhancement for older browsers

## Development

For development mode with auto-restart:
```bash
npm run dev
```

## Deployment

1. Upload all files to web server
2. Ensure Node.js is installed on server
3. Run `npm install` and `npm start`
4. Configure reverse proxy (nginx/Apache) if needed
5. Set up SSL certificate for HTTPS

## Future Enhancements

- Image optimization and lazy loading
- Advanced search with autocomplete
- Partner grouping by practice areas
- Export functionality for partner lists
- Admin interface for data management
- Integration with firm's existing systems
