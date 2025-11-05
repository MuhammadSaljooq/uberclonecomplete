# Google Maps Setup Guide

## Getting Your Google Maps API Key

1. **Go to Google Cloud Console**
   - Visit: https://console.cloud.google.com/

2. **Create a New Project** (or select existing)
   - Click on the project dropdown at the top
   - Click "New Project"
   - Enter project name: "UberMark"
   - Click "Create"

3. **Enable Required APIs**
   - Go to "APIs & Services" > "Library"
   - Search and enable these APIs:
     - **Maps JavaScript API**
     - **Places API**
     - **Directions API**
     - **Geocoding API**

4. **Create API Key**
   - Go to "APIs & Services" > "Credentials"
   - Click "Create Credentials" > "API Key"
   - Copy your API key

5. **Restrict API Key (Recommended for Production)**
   - Click on your API key to edit it
   - Under "Application restrictions":
     - Select "HTTP referrers (web sites)"
     - Add your domain (e.g., `localhost:3000/*`, `yourdomain.com/*`)
   - Under "API restrictions":
     - Select "Restrict key"
     - Select: Maps JavaScript API, Places API, Directions API, Geocoding API
   - Click "Save"

## Adding API Key to Your App

1. **Open `frontend/public/index.html`**

2. **Replace `YOUR_API_KEY` with your actual API key:**
   ```html
   <script src="https://maps.googleapis.com/maps/api/js?key=YOUR_ACTUAL_API_KEY&libraries=places,directions"></script>
   ```

   Example:
   ```html
   <script src="https://maps.googleapis.com/maps/api/js?key=AIzaSyBxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx&libraries=places,directions"></script>
   ```

## Features Included

✅ **Google Places Autocomplete** - Type-ahead address suggestions
✅ **Interactive Map** - Visual map display
✅ **Pickup & Dropoff Markers** - Green marker (A) for pickup, Red marker (B) for dropoff
✅ **Route Visualization** - Shows driving route between locations
✅ **Auto-adjusting Map** - Automatically zooms to show entire route

## Testing

1. Start your frontend:
   ```bash
   cd frontend
   npm start
   ```

2. Navigate to the "Book Trip" page

3. Start typing an address in the pickup or dropoff fields
   - You should see Google Places autocomplete suggestions

4. Select locations and watch the map update with markers and route

## Troubleshooting

### Map not loading?
- Check browser console for errors
- Verify API key is correct in `index.html`
- Ensure all required APIs are enabled in Google Cloud Console
- Check API key restrictions (for localhost, allow `localhost:3000/*`)

### Autocomplete not working?
- Make sure Places API is enabled
- Check that API key has Places API access
- Verify the script tag includes `libraries=places`

### Route not showing?
- Ensure Directions API is enabled
- Check that both pickup and dropoff locations are set
- Verify the script tag includes `libraries=directions`

## Cost Considerations

Google Maps Platform offers:
- **$200 free credit per month** for Maps, Routes, and Places
- This covers approximately:
  - 28,000 map loads
  - 40,000 directions requests
  - 17,000 autocomplete requests

For development and small-scale use, this should be sufficient.

## Security Best Practices

1. **Restrict API Key** - Always restrict your API key to specific domains/APIs
2. **Use Environment Variables** - For production, consider loading API key from environment variables
3. **Monitor Usage** - Set up billing alerts in Google Cloud Console
4. **Rotate Keys** - Regularly rotate API keys if compromised

## Alternative: Using Environment Variables

For better security, you can load the API key from environment variables:

1. Create `.env` file in `frontend/`:
   ```
   REACT_APP_GOOGLE_MAPS_API_KEY=your_api_key_here
   ```

2. Update `index.html`:
   ```html
   <script src={`https://maps.googleapis.com/maps/api/js?key=${process.env.REACT_APP_GOOGLE_MAPS_API_KEY}&libraries=places,directions`}></script>
   ```

   Note: This requires modifying the HTML generation, or you can use a custom script loader in your React component.


