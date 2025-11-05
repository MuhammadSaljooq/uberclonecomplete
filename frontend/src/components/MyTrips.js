import React, { useState, useEffect } from 'react';
import { Link } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import axios from 'axios';
import '../App.css';

function MyTrips() {
  const { user, logout } = useAuth();
  const [trips, setTrips] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    fetchTrips();
  }, []);

  const fetchTrips = async () => {
    try {
      const response = await axios.get('/api/trips');
      setTrips(response.data);
    } catch (err) {
      setError('Failed to load trips. Please try again.');
    } finally {
      setLoading(false);
    }
  };

  const formatDate = (dateString) => {
    const date = new Date(dateString);
    return date.toLocaleDateString('en-US', { 
      year: 'numeric', 
      month: 'long', 
      day: 'numeric' 
    });
  };

  const formatTime = (timeString) => {
    if (!timeString) return '';
    const [hours, minutes] = timeString.split(':');
    const hour = parseInt(hours);
    const ampm = hour >= 12 ? 'PM' : 'AM';
    const displayHour = hour % 12 || 12;
    return `${displayHour}:${minutes} ${ampm}`;
  };

  const getStatusClass = (status) => {
    return `status status-${status.toLowerCase()}`;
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
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '24px' }}>
          <h1>My Trips</h1>
          <Link to="/book">
            <button className="btn">Book New Trip</button>
          </Link>
        </div>

        {loading && <div style={{ textAlign: 'center', padding: '40px' }}>Loading trips...</div>}
        
        {error && <div className="error" style={{ marginBottom: '20px' }}>{error}</div>}

        {!loading && trips.length === 0 && (
          <div className="card" style={{ textAlign: 'center', padding: '40px' }}>
            <p style={{ marginBottom: '20px', color: '#666' }}>You don't have any trips yet.</p>
            <Link to="/book">
              <button className="btn">Book Your First Trip</button>
            </Link>
          </div>
        )}

        {!loading && trips.map((trip) => (
          <div key={trip.id} className="card trip-card">
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: '12px' }}>
              <h3>Trip #{trip.id}</h3>
              <span className={getStatusClass(trip.status)}>{trip.status}</span>
            </div>
            
            <div className="trip-info">
              <div className="trip-info-item">
                <span className="trip-info-label">Pickup</span>
                <span className="trip-info-value">{trip.pickupLocation}</span>
              </div>
              <div className="trip-info-item">
                <span className="trip-info-label">Drop-off</span>
                <span className="trip-info-value">{trip.dropoffLocation}</span>
              </div>
              <div className="trip-info-item">
                <span className="trip-info-label">Date</span>
                <span className="trip-info-value">{formatDate(trip.tripDate)}</span>
              </div>
              <div className="trip-info-item">
                <span className="trip-info-label">Time</span>
                <span className="trip-info-value">{formatTime(trip.tripTime)}</span>
              </div>
              <div className="trip-info-item">
                <span className="trip-info-label">Vehicle</span>
                <span className="trip-info-value">{trip.vehicleType}</span>
              </div>
              <div className="trip-info-item">
                <span className="trip-info-label">Passengers</span>
                <span className="trip-info-value">{trip.passengerCount}</span>
              </div>
            </div>

            {trip.estimatedFare && (
              <div style={{ marginTop: '16px', paddingTop: '16px', borderTop: '1px solid #eee' }}>
                <span className="trip-info-label">Estimated Fare</span>
                <span style={{ fontSize: '20px', fontWeight: 'bold', color: '#000' }}>
                  ${trip.estimatedFare.toFixed(2)}
                </span>
              </div>
            )}
          </div>
        ))}
      </div>
    </div>
  );
}

export default MyTrips;

