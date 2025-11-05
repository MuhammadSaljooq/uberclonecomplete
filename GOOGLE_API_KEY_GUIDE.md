# How to Get Google Maps API Key - Step by Step Guide

## Quick Overview
You need a Google Maps API key to enable the map features on the Book Trip page. Google provides $200 free credit per month, which is enough for most development and small-scale use.

## Step-by-Step Instructions

### Step 1: Create a Google Cloud Account
1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Sign in with your Google account (or create one if needed)
3. Accept the terms of service if prompted

### Step 2: Create a New Project
1. Click on the **project dropdown** at the top of the page (next to "Google Cloud")
2. Click **"New Project"**
3. Enter project name: **"UberMark"** (or any name you prefer)
4. Click **"Create"**
5. Wait a few seconds for the project to be created
6. Select your new project from the dropdown

### Step 3: Enable Required APIs
You need to enable 4 APIs:

#### Option A: Enable via API Library (Recommended)
1. Click the **hamburger menu** (☰) in the top left
2. Go to **"APIs & Services"** → **"Library"**
3. Search for and enable each of these APIs:

   **a) Maps JavaScript API**
   - Search: "Maps JavaScript API"
   - Click on it
   - Click **"Enable"** button

   **b) Places API**
   - Search: "Places API"
   - Click on it
   - Click **"Enable"** button

   **c) Directions API**
   - Search: "Directions API"
   - Click on it
   - Click **"Enable"** button

   **d) Geocoding API**
   - Search: "Geocoding API"
   - Click on it
   - Click **"Enable"** button

#### Option B: Quick Enable (Faster)
Go directly to these URLs (you'll need to enable each):
- [Maps JavaScript API](https://console.cloud.google.com/apis/library/maps-backend.googleapis.com)
- [Places API](https://console.cloud.google.com/apis/library/places-backend.googleapis.com)
- [Directions API](https://console.cloud.google.com/apis/library/directions-backend.googleapis.com)
- [Geocoding API](https://console.cloud.google.com/apis/library/geocoding-backend.googleapis.com)

Click **"Enable"** on each page.

### Step 4: Create API Key
1. Go to **"APIs & Services"** → **"Credentials"** (from the hamburger menu)
2. Click **"+ CREATE CREDENTIALS"** at the top
3. Select **"API key"**
4. Your API key will be created and displayed
5. **Copy the API key** - it looks like: `AIzaSyBxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx`

### Step 5: Restrict API Key (Important for Security)
1. Click on your newly created API key to edit it
2. Under **"Application restrictions"**:
   - Select **"HTTP referrers (web sites)"**
   - Click **"Add an item"**
   - Add: `http://localhost:3000/*`
   - Add: `http://localhost:3000` (without wildcard)
   - For production, add your domain: `https://yourdomain.com/*`
3. Under **"API restrictions"**:
   - Select **"Restrict key"**
   - Check these APIs:
     - ✅ Maps JavaScript API
     - ✅ Places API
     - ✅ Directions API
     - ✅ Geocoding API
4. Click **"Save"**

### Step 6: Add API Key to Your App
1. Open `frontend/public/index.html`
2. Find this line:
   ```html
   <script src="https://maps.googleapis.com/maps/api/js?key=YOUR_API_KEY&libraries=places,directions"></script>
   ```
3. Replace `YOUR_API_KEY` with your actual API key:
   ```html
   <script src="https://maps.googleapis.com/maps/api/js?key=AIzaSyBxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx&libraries=places,directions"></script>
   ```
4. Save the file

### Step 7: Test It
1. Restart your frontend if it's running:
   ```bash
   cd frontend
   npm start
   ```
2. Go to the "Book Trip" page
3. You should see the map loading
4. Try typing an address - autocomplete should work

## Troubleshooting

### Map Not Loading?
- Check browser console (F12) for errors
- Verify API key is correct in `index.html`
- Make sure all 4 APIs are enabled
- Check API key restrictions allow `localhost:3000`

### "This page can't load Google Maps correctly" Error?
- Check if API key restrictions are too strict
- Verify Maps JavaScript API is enabled
- Check billing account is set up (free tier still needs billing)

### Autocomplete Not Working?
- Verify Places API is enabled
- Check that `libraries=places` is in the script tag
- Check browser console for errors

### Route Not Showing?
- Verify Directions API is enabled
- Check that `libraries=directions` is in the script tag

## Billing Setup (Required Even for Free Tier)

Google requires a billing account even for the free tier:

1. Go to **"Billing"** in the hamburger menu
2. Click **"Link a billing account"** or **"Create billing account"**
3. Enter your payment information (credit card)
4. **Don't worry** - Google gives $200 free credit per month
5. This covers approximately:
   - 28,000 map loads
   - 40,000 directions requests
   - 17,000 autocomplete requests

**You won't be charged** unless you exceed the free tier limits.

## Cost Information

### Free Tier ($200/month credit):
- **Maps JavaScript API**: $7 per 1,000 loads
- **Places API**: $17 per 1,000 requests
- **Directions API**: $5 per 1,000 requests
- **Geocoding API**: $5 per 1,000 requests

### For Development:
- Local development typically uses < 1,000 requests/month
- You'll stay well within the free tier

## Security Best Practices

1. **Always restrict your API key** - Don't use unrestricted keys
2. **Use different keys** for development and production
3. **Monitor usage** - Set up billing alerts
4. **Rotate keys** if compromised

## Quick Reference

- **Google Cloud Console**: https://console.cloud.google.com/
- **API Library**: https://console.cloud.google.com/apis/library
- **Credentials**: https://console.cloud.google.com/apis/credentials
- **Billing**: https://console.cloud.google.com/billing

## Video Tutorial
If you prefer visual guidance, search YouTube for: "How to get Google Maps API key 2024"

## Need Help?
- Check the [Google Maps Platform Documentation](https://developers.google.com/maps/documentation)
- See `frontend/GOOGLE_MAPS_SETUP.md` for technical details
- Check browser console for specific error messages


