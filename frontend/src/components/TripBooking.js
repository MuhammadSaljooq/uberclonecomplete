import React, { useState, useEffect, useRef } from 'react';
import { useNavigate } from 'react-router-dom';
import { Link } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import axios from 'axios';
import '../App.css';

function TripBooking() {
  const { user, logout } = useAuth();
  const navigate = useNavigate();
  const [formData, setFormData] = useState({
    pickupLocation: '',
    dropoffLocation: '',
    tripDate: '',
    tripTime: '',
    vehicleType: 'standard',
    passengerCount: 1
  });
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');
  const [mapLoaded, setMapLoaded] = useState(false);
  const [map, setMap] = useState(null);
  const [pickupMarker, setPickupMarker] = useState(null);
  const [dropoffMarker, setDropoffMarker] = useState(null);
  const [directionsRenderer, setDirectionsRenderer] = useState(null);
  
  const mapRef = useRef(null);
  const pickupInputRef = useRef(null);
  const dropoffInputRef = useRef(null);
  const pickupAutocompleteRef = useRef(null);
  const dropoffAutocompleteRef = useRef(null);

  // Initialize Google Maps
  useEffect(() => {
    if (window.google && window.google.maps) {
      setMapLoaded(true);
      initializeMap();
      initializeAutocomplete();
    } else {
      // Wait for Google Maps to load
      const checkGoogleMaps = setInterval(() => {
        if (window.google && window.google.maps) {
          setMapLoaded(true);
          initializeMap();
          initializeAutocomplete();
          clearInterval(checkGoogleMaps);
        }
      }, 100);

      return () => clearInterval(checkGoogleMaps);
    }
  }, []);

  const initializeMap = () => {
    if (!mapRef.current || !window.google) return;

    const defaultCenter = { lat: 40.7128, lng: -74.0060 }; // New York City
    const mapInstance = new window.google.maps.Map(mapRef.current, {
      center: defaultCenter,
      zoom: 13,
      mapTypeControl: false,
      streetViewControl: false,
      fullscreenControl: true,
    });

    setMap(mapInstance);
    
    // Initialize directions renderer
    const directionsRendererInstance = new window.google.maps.DirectionsRenderer({
      map: mapInstance,
      suppressMarkers: true, // We'll use custom markers
    });
    setDirectionsRenderer(directionsRendererInstance);
  };

  const initializeAutocomplete = () => {
    if (!pickupInputRef.current || !dropoffInputRef.current || !window.google) return;

    // Initialize autocomplete for pickup location
    const pickupAutocomplete = new window.google.maps.places.Autocomplete(
      pickupInputRef.current,
      { types: ['geocode'] }
    );
    pickupAutocompleteRef.current = pickupAutocomplete;

    pickupAutocomplete.addListener('place_changed', () => {
      const place = pickupAutocomplete.getPlace();
      if (place.formatted_address) {
        setFormData(prev => ({
          ...prev,
          pickupLocation: place.formatted_address
        }));
        updatePickupMarker(place.geometry.location);
        updateRoute();
      }
    });

    // Initialize autocomplete for dropoff location
    const dropoffAutocomplete = new window.google.maps.places.Autocomplete(
      dropoffInputRef.current,
      { types: ['geocode'] }
    );
    dropoffAutocompleteRef.current = dropoffAutocomplete;

    dropoffAutocomplete.addListener('place_changed', () => {
      const place = dropoffAutocomplete.getPlace();
      if (place.formatted_address) {
        setFormData(prev => ({
          ...prev,
          dropoffLocation: place.formatted_address
        }));
        updateDropoffMarker(place.geometry.location);
        updateRoute();
      }
    });
  };

  const updatePickupMarker = (location) => {
    if (!map || !location) return;

    if (pickupMarker) {
      pickupMarker.setPosition(location);
    } else {
      const marker = new window.google.maps.Marker({
        position: location,
        map: map,
        label: 'A',
        title: 'Pickup Location',
        icon: {
          path: window.google.maps.SymbolPath.CIRCLE,
          scale: 8,
          fillColor: '#00FF00',
          fillOpacity: 1,
          strokeColor: '#FFFFFF',
          strokeWeight: 2,
        },
      });
      setPickupMarker(marker);
    }
    map.panTo(location);
  };

  const updateDropoffMarker = (location) => {
    if (!map || !location) return;

    if (dropoffMarker) {
      dropoffMarker.setPosition(location);
    } else {
      const marker = new window.google.maps.Marker({
        position: location,
        map: map,
        label: 'B',
        title: 'Drop-off Location',
        icon: {
          path: window.google.maps.SymbolPath.CIRCLE,
          scale: 8,
          fillColor: '#FF0000',
          fillOpacity: 1,
          strokeColor: '#FFFFFF',
          strokeWeight: 2,
        },
      });
      setDropoffMarker(marker);
    }
    map.panTo(location);
  };

  const updateRoute = () => {
    if (!directionsRenderer || !formData.pickupLocation || !formData.dropoffLocation) return;

    const directionsService = new window.google.maps.DirectionsService();
    
    directionsService.route(
      {
        origin: formData.pickupLocation,
        destination: formData.dropoffLocation,
        travelMode: window.google.maps.TravelMode.DRIVING,
      },
      (result, status) => {
        if (status === 'OK' && directionsRenderer) {
          directionsRenderer.setDirections(result);
          
          // Adjust map bounds to show entire route
          const bounds = new window.google.maps.LatLngBounds();
          result.routes[0].legs[0].steps.forEach((step) => {
            bounds.extend(step.start_location);
            bounds.extend(step.end_location);
          });
          map.fitBounds(bounds);
        }
      }
    );
  };

  const handleChange = (e) => {
    setFormData({
      ...formData,
      [e.target.name]: e.target.value
    });
    setError('');
    setSuccess('');
  };

  const handleLocationChange = (type, value) => {
    setFormData({
      ...formData,
      [type]: value
    });
    
    // Try to geocode and update marker
    if (value && window.google) {
      const geocoder = new window.google.maps.Geocoder();
      geocoder.geocode({ address: value }, (results, status) => {
        if (status === 'OK' && results[0]) {
          if (type === 'pickupLocation') {
            updatePickupMarker(results[0].geometry.location);
          } else {
            updateDropoffMarker(results[0].geometry.location);
          }
          updateRoute();
        }
      });
    }
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setLoading(true);
    setError('');
    setSuccess('');

    try {
      const response = await axios.post('/api/trips', formData);
      setSuccess('Trip booked successfully! Redirecting...');
      setTimeout(() => {
        navigate('/trips');
      }, 2000);
    } catch (err) {
      setError(err.response?.data?.message || 'Failed to book trip. Please try again.');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div>
      <header className="header">
        <div className="header-content">
          <div className="logo">UberMark</div>
          <nav className="nav-links">
            <Link to="/">Home</Link>
            <Link to="/book">Book Trip</Link>
            <Link to="/trips">My Trips</Link>
            <span style={{ color: 'white', marginLeft: '10px' }}>
              {user?.firstName} {user?.lastName}
            </span>
            <button 
              onClick={logout} 
              style={{ 
                background: 'transparent', 
                border: '1px solid white', 
                color: 'white', 
                padding: '6px 12px', 
                borderRadius: '4px',
                cursor: 'pointer',
                marginLeft: '10px'
              }}
            >
              Logout
            </button>
          </nav>
        </div>
      </header>

      <div className="container" style={{ marginTop: '40px' }}>
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '20px', alignItems: 'start' }}>
          {/* Form Section */}
          <div className="card">
            <h1 style={{ marginBottom: '24px' }}>Book a Trip</h1>
            
            <form onSubmit={handleSubmit}>
              <div className="form-group">
                <label htmlFor="pickupLocation">Pickup Location *</label>
                <input
                  ref={pickupInputRef}
                  type="text"
                  id="pickupLocation"
                  name="pickupLocation"
                  value={formData.pickupLocation}
                  onChange={(e) => handleLocationChange('pickupLocation', e.target.value)}
                  required
                  placeholder="Enter pickup address"
                  className="map-autocomplete-input"
                />
              </div>

              <div className="form-group">
                <label htmlFor="dropoffLocation">Drop-off Location *</label>
                <input
                  ref={dropoffInputRef}
                  type="text"
                  id="dropoffLocation"
                  name="dropoffLocation"
                  value={formData.dropoffLocation}
                  onChange={(e) => handleLocationChange('dropoffLocation', e.target.value)}
                  required
                  placeholder="Enter drop-off address"
                  className="map-autocomplete-input"
                />
              </div>

              <div className="form-group">
                <label htmlFor="tripDate">Trip Date *</label>
                <input
                  type="date"
                  id="tripDate"
                  name="tripDate"
                  value={formData.tripDate}
                  onChange={handleChange}
                  required
                  min={new Date().toISOString().split('T')[0]}
                />
              </div>

              <div className="form-group">
                <label htmlFor="tripTime">Trip Time *</label>
                <input
                  type="time"
                  id="tripTime"
                  name="tripTime"
                  value={formData.tripTime}
                  onChange={handleChange}
                  required
                />
              </div>

              <div className="form-group">
                <label htmlFor="vehicleType">Vehicle Type *</label>
                <select
                  id="vehicleType"
                  name="vehicleType"
                  value={formData.vehicleType}
                  onChange={handleChange}
                  required
                >
                  <option value="standard">Standard</option>
                  <option value="premium">Premium</option>
                  <option value="xl">XL</option>
                </select>
              </div>

              <div className="form-group">
                <label htmlFor="passengerCount">Number of Passengers *</label>
                <input
                  type="number"
                  id="passengerCount"
                  name="passengerCount"
                  value={formData.passengerCount}
                  onChange={handleChange}
                  required
                  min="1"
                  max="8"
                />
              </div>

              {error && <div className="error">{error}</div>}
              {success && <div className="success">{success}</div>}

              <button
                type="submit"
                className="btn"
                disabled={loading}
                style={{ width: '100%', marginTop: '10px' }}
              >
                {loading ? 'Booking...' : 'Book Trip'}
              </button>
            </form>
          </div>

          {/* Map Section */}
          <div className="card" style={{ padding: 0, overflow: 'hidden' }}>
            <div style={{ padding: '16px', borderBottom: '1px solid #eee' }}>
              <h2 style={{ margin: 0, fontSize: '20px' }}>Route Map</h2>
              <p style={{ margin: '8px 0 0 0', fontSize: '14px', color: '#666' }}>
                Select locations to see the route
              </p>
            </div>
            <div 
              ref={mapRef} 
              style={{ width: '100%', height: '500px' }}
            />
            {!mapLoaded && (
              <div style={{ 
                width: '100%', 
                height: '500px', 
                display: 'flex', 
                alignItems: 'center', 
                justifyContent: 'center',
                background: '#f5f5f5'
              }}>
                <div style={{ textAlign: 'center' }}>
                  <p>Loading map...</p>
                  <p style={{ fontSize: '12px', color: '#666', marginTop: '8px' }}>
                    Make sure to add your Google Maps API key in index.html
                  </p>
                </div>
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}

export default TripBooking;
