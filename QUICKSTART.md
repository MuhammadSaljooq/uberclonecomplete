# Quick Start Guide

## Prerequisites Installation

### Install Node.js and npm
```bash
# macOS
brew install node

# Or download from https://nodejs.org/
```

### Install Java 17
```bash
# macOS
brew install openjdk@17

# Verify
java -version
```

### Install Maven
```bash
# macOS
brew install maven

# Verify
mvn -version
```

### Install MySQL
```bash
# macOS
brew install mysql

# Start MySQL
brew services start mysql
```

## Setup Steps

### 1. Database Setup (5 minutes)

**First, fix MySQL credentials:**

```bash
# Test your MySQL connection
./database/test-mysql-connection.sh

# Or manually test:
mysql -u root -p
# Enter your MySQL password when prompted
```

**Update database credentials in `backend/src/main/resources/application.properties`:**
- Change `spring.datasource.username` if needed
- Change `spring.datasource.password` to your actual MySQL password

**Then create database and tables:**

```bash
# Create database and tables
mysql -u root -p < database/schema.sql

# Or manually:
mysql -u root -p
CREATE DATABASE ubermark;
USE ubermark;
# Then copy/paste content from database/schema.sql
```

**Having password issues?** See `database/SETUP.md` for detailed troubleshooting.

### 2. Backend Setup (5 minutes)

```bash
cd backend

# Update database credentials in src/main/resources/application.properties
# Change: spring.datasource.username and spring.datasource.password

# Run backend
mvn spring-boot:run
```

Backend will be available at: `http://localhost:8080`

### 3. Frontend Setup (3 minutes)

```bash
# Open a new terminal
cd frontend

# Install dependencies
npm install

# Start frontend
npm start
```

Frontend will be available at: `http://localhost:3000`

## Testing the Application

1. Open browser: `http://localhost:3000`
2. Click "Book a Trip"
3. Fill in the form:
   - Pickup: "123 Main St, New York, NY"
   - Drop-off: "456 Park Ave, New York, NY"
   - Date: Select a future date
   - Time: Select a time
   - Vehicle: Standard
   - Passengers: 2
4. Click "Book Trip"
5. View your trip in "My Trips"

## API Testing with cURL

```bash
# Get all trips
curl http://localhost:8080/api/trips

# Create a trip
curl -X POST http://localhost:8080/api/trips \
  -H "Content-Type: application/json" \
  -d '{
    "pickupLocation": "123 Main St",
    "dropoffLocation": "456 Park Ave",
    "tripDate": "2024-01-15",
    "tripTime": "10:00",
    "vehicleType": "standard",
    "passengerCount": 2
  }'
```

## Troubleshooting

### Backend won't start
- Check MySQL is running: `brew services list`
- Verify database credentials in `application.properties`
- Check port 8080 is not in use: `lsof -i :8080`

### Frontend can't connect to backend
- Verify backend is running on port 8080
- Check CORS configuration in backend
- Check browser console for errors

### Database connection errors
- Verify MySQL is running
- Check username/password in `application.properties`
- Ensure database `ubermark` exists

## Next Steps

- See [README.md](README.md) for full documentation
- See [aws/README.md](aws/README.md) for deployment instructions

