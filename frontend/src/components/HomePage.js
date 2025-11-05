import React from 'react';
import { Link } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';
import '../App.css';

function HomePage() {
  const { isAuthenticated, user, logout } = useAuth();
  const famousDestinations = [
    { 
      name: 'Times Square', 
      location: 'New York, NY', 
      icon: '🎭',
      image: 'https://images.unsplash.com/photo-1496442226666-8d4d0e62e6e9?w=800&h=600&fit=crop'
    },
    { 
      name: 'Golden Gate Bridge', 
      location: 'San Francisco, CA', 
      icon: '🌉',
      image: 'https://images.unsplash.com/photo-1501594907352-04cda38ebc29?w=800&h=600&fit=crop'
    },
    { 
      name: 'Hollywood Boulevard', 
      location: 'Los Angeles, CA', 
      icon: '🎬',
      image: 'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=800&h=600&fit=crop'
    },
    { 
      name: 'Navy Pier', 
      location: 'Chicago, IL', 
      icon: '🎡',
      image: 'https://images.unsplash.com/photo-1516259762381-22954d7d3ad2?w=800&h=600&fit=crop'
    },
    { 
      name: 'Space Needle', 
      location: 'Seattle, WA', 
      icon: '🗼',
      image: 'https://images.unsplash.com/photo-1480714378408-67cf0d13bc1b?w=800&h=600&fit=crop'
    },
    { 
      name: 'Fenway Park', 
      location: 'Boston, MA', 
      icon: '⚾',
      image: 'https://images.unsplash.com/photo-1566577134772-3e4a5b41e4e4?w=800&h=600&fit=crop'
    },
  ];

  const testimonials = [
    {
      name: 'Sarah Johnson',
      role: 'Business Executive',
      image: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=400&h=400&fit=crop&crop=faces',
      rating: 5,
      text: 'UberMark has been my go-to service for all business trips. Reliable, professional drivers, and always on time. Highly recommend!'
    },
    {
      name: 'Michael Chen',
      role: 'Tourist',
      image: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400&h=400&fit=crop&crop=faces',
      rating: 5,
      text: 'Used UberMark during my vacation and it was fantastic! Easy booking, clean vehicles, and friendly drivers. Made my trip so much easier.'
    },
    {
      name: 'Emily Rodriguez',
      role: 'Student',
      image: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=400&h=400&fit=crop&crop=faces',
      rating: 5,
      text: 'As a student, I love how affordable and convenient UberMark is. The app is easy to use and I\'ve never had any issues. Great service!'
    },
    {
      name: 'David Thompson',
      role: 'Frequent Traveler',
      image: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400&h=400&fit=crop&crop=faces',
      rating: 5,
      text: 'I travel frequently for work and UberMark never disappoints. The premium vehicles are worth every penny. Excellent service quality!'
    },
  ];

  const handleDestinationClick = (destination) => {
    // Navigate to booking page with destination pre-filled
    // You can enhance this later to pre-fill the form
    window.location.href = '/book';
  };

  return (
    <div>
      <header className="header">
        <div className="header-content">
          <div className="logo">UberMark</div>
          <nav className="nav-links">
            <Link to="/">Home</Link>
            {isAuthenticated ? (
              <>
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
              </>
            ) : (
              <>
                <Link to="/login">Login</Link>
                <Link to="/register">Register</Link>
              </>
            )}
          </nav>
        </div>
      </header>
      
      <div className="container" style={{ marginTop: '40px' }}>
        {/* Hero Section */}
        <div className="card hero-section">
          <h1 style={{ marginBottom: '20px', fontSize: '32px' }}>Welcome to UberMark</h1>
          <p style={{ marginBottom: '30px', fontSize: '18px', color: '#666' }}>
            Book your trips easily and manage your travel schedule. Experience reliable, comfortable rides to your favorite destinations.
          </p>
          <Link to="/book">
            <button className="btn">Book a Trip</button>
          </Link>
        </div>
        
        {/* Features Section */}
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(300px, 1fr))', gap: '20px', marginTop: '30px' }}>
          <div className="card">
            <h2 style={{ marginBottom: '12px' }}>Easy Booking</h2>
            <p style={{ color: '#666' }}>Quick and simple trip booking process. Just enter your details and you're done.</p>
          </div>
          <div className="card">
            <h2 style={{ marginBottom: '12px' }}>Manage Trips</h2>
            <p style={{ color: '#666' }}>View and manage all your booked trips in one place.</p>
          </div>
          <div className="card">
            <h2 style={{ marginBottom: '12px' }}>Reliable Service</h2>
            <p style={{ color: '#666' }}>Safe and reliable transportation for all your travel needs.</p>
          </div>
        </div>

        {/* Famous Destinations Section */}
        <div style={{ marginTop: '60px' }}>
          <h2 style={{ fontSize: '28px', marginBottom: '10px', textAlign: 'center' }}>Popular Destinations</h2>
          <p style={{ textAlign: 'center', color: '#666', marginBottom: '30px' }}>
            Explore these famous locations with UberMark
          </p>
          <div className="destinations-grid">
            {famousDestinations.map((destination, index) => (
              <div 
                key={index} 
                className="destination-card"
                onClick={() => handleDestinationClick(destination)}
              >
                <div className="destination-image-container">
                  <img 
                    src={destination.image} 
                    alt={destination.name}
                    className="destination-image"
                    loading="lazy"
                    onError={(e) => {
                      e.target.style.display = 'none';
                      const fallback = e.target.parentElement.querySelector('.destination-icon-fallback');
                      if (fallback) {
                        fallback.style.display = 'flex';
                      }
                    }}
                  />
                  <div className="destination-icon-fallback">
                    {destination.icon}
                  </div>
                </div>
                <h3 className="destination-name">{destination.name}</h3>
                <p className="destination-location">{destination.location}</p>
              </div>
            ))}
          </div>
        </div>

        {/* Testimonials Section */}
        <div style={{ marginTop: '60px', marginBottom: '40px' }}>
          <h2 style={{ fontSize: '28px', marginBottom: '10px', textAlign: 'center' }}>What Our Customers Say</h2>
          <p style={{ textAlign: 'center', color: '#666', marginBottom: '30px' }}>
            Don't just take our word for it - hear from our satisfied customers
          </p>
          <div className="testimonials-grid">
            {testimonials.map((testimonial, index) => (
              <div key={index} className="testimonial-card">
                <div className="testimonial-header">
                  <div className="testimonial-avatar">
                    <img 
                      src={testimonial.image} 
                      alt={testimonial.name}
                      className="testimonial-avatar-img"
                      onError={(e) => {
                        e.target.style.display = 'none';
                        const fallback = e.target.parentElement.querySelector('.testimonial-avatar-fallback');
                        if (fallback) {
                          fallback.style.display = 'flex';
                        }
                      }}
                    />
                    <div className="testimonial-avatar-fallback">
                      {testimonial.name.charAt(0)}
                    </div>
                  </div>
                  <div className="testimonial-info">
                    <h3 className="testimonial-name">{testimonial.name}</h3>
                    <p className="testimonial-role">{testimonial.role}</p>
                  </div>
                </div>
                <div className="testimonial-rating">
                  {'⭐'.repeat(testimonial.rating)}
                </div>
                <p className="testimonial-text">"{testimonial.text}"</p>
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
}

export default HomePage;

