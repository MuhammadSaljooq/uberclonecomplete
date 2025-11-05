# UberMark - Trip Booking Application

A simple trip booking application similar to Uber, built with React frontend, Java Spring Boot backend, MySQL database, and AWS deployment support.

## Features

- 🚗 Book trips with pickup and drop-off locations
- 🗺️ **Google Maps integration** - Interactive map with route visualization
- 🔍 **Address autocomplete** - Google Places autocomplete for easy location selection
- 📅 Schedule trips for future dates
- 🚙 Choose vehicle types (Standard, Premium, XL)
- 👥 Select number of passengers
- 📋 View and manage all trips
- 💰 Automatic fare estimation
- 🔄 Trip status tracking (Pending, Confirmed, Completed, Cancelled)

## Tech Stack

### Frontend
- **React 18** - UI framework
- **React Router** - Navigation
- **Axios** - HTTP client
- **CSS3** - Styling

### Backend
- **Java 17** - Programming language
- **Spring Boot 3.2** - Framework
- **Spring Data JPA** - Database access
- **MySQL** - Database
- **Maven** - Build tool

### Deployment
- **AWS EC2** - Backend hosting
- **AWS Lambda** - Serverless functions (optional)
- **AWS RDS** - Managed MySQL database (optional)

## Project Structure

```
ubermark2/
├── frontend/              # React frontend application
│   ├── public/
│   ├── src/
│   │   ├── components/   # React components
│   │   ├── App.js
│   │   └── index.js
│   └── package.json
├── backend/              # Spring Boot backend
│   ├── src/
│   │   ├── main/
│   │   │   ├── java/com/ubermark/
│   │   │   │   ├── controller/  # REST controllers
│   │   │   │   ├── service/     # Business logic
│   │   │   │   ├── repository/  # Data access
│   │   │   │   ├── model/       # Entity models
│   │   │   │   └── dto/         # Data transfer objects
│   │   │   └── resources/
│   │   │       └── application.properties
│   └── pom.xml
├── database/             # Database scripts
│   └── schema.sql
├── aws/                  # AWS deployment configs
│   ├── ec2-deploy.sh
│   └── lambda/
└── README.md
```

## Prerequisites

- **Node.js** 16+ and npm
- **Java** 17+
- **Maven** 3.6+
- **MySQL** 8.0+
- **Google Maps API Key** (for map features) - See [GOOGLE_MAPS_SETUP.md](frontend/GOOGLE_MAPS_SETUP.md)
- **AWS Account** (for deployment)

## Local Development Setup

### 1. Database Setup

```bash
# Start MySQL server
mysql -u root -p

# Create database
mysql -u root -p < database/schema.sql
```

Or manually:
```sql
CREATE DATABASE ubermark;
USE ubermark;
-- Run schema.sql content
```

### 2. Backend Setup

```bash
cd backend

# Update database credentials in src/main/resources/application.properties
# Edit: spring.datasource.username and spring.datasource.password

# Run the application
mvn spring-boot:run
```

Backend will start on `http://localhost:8080`

### 3. Frontend Setup

```bash
cd frontend

# Install dependencies
npm install

# Add Google Maps API Key (Required for map features)
# Edit frontend/public/index.html and replace YOUR_API_KEY with your Google Maps API key
# See frontend/GOOGLE_MAPS_SETUP.md for detailed instructions

# Start development server
npm start
```

Frontend will start on `http://localhost:3000`

**Note:** To use the map features on the Book Trip page, you need to:
1. Get a Google Maps API key (free tier available)
2. Enable Maps JavaScript API, Places API, and Directions API
3. Add your API key to `frontend/public/index.html`
4. See `frontend/GOOGLE_MAPS_SETUP.md` for complete setup instructions

## API Endpoints

### Trips

- `GET /api/trips` - Get all trips
- `GET /api/trips/{id}` - Get trip by ID
- `POST /api/trips` - Create a new trip
- `PUT /api/trips/{id}/status?status={status}` - Update trip status
- `DELETE /api/trips/{id}` - Delete a trip

### Example Request

```bash
POST /api/trips
Content-Type: application/json

{
  "pickupLocation": "123 Main St, New York, NY",
  "dropoffLocation": "456 Park Ave, New York, NY",
  "tripDate": "2024-01-15",
  "tripTime": "10:00",
  "vehicleType": "standard",
  "passengerCount": 2
}
```

## Deployment

### AWS EC2 Deployment

See [aws/README.md](aws/README.md) for detailed EC2 deployment instructions.

Quick steps:
1. Build backend: `cd backend && mvn clean package`
2. Deploy to EC2 using `aws/ec2-deploy.sh`
3. Update frontend API base URL to EC2 endpoint

### AWS Lambda Deployment

See [aws/lambda/README.md](aws/lambda/README.md) for Lambda deployment instructions.

## Environment Variables

### Backend (application.properties)

```properties
# Database
spring.datasource.url=jdbc:mysql://localhost:3306/ubermark
spring.datasource.username=root
spring.datasource.password=your_password

# Server
server.port=8080
```

### Frontend

Update API base URL in `src/components/TripBooking.js` and `src/components/MyTrips.js` if backend is deployed elsewhere.

## Building for Production

### Frontend

```bash
cd frontend
npm run build
```

Output will be in `frontend/build/` directory.

### Backend

```bash
cd backend
mvn clean package
```

JAR file will be in `backend/target/ubermark-backend-1.0.0.jar`

## Testing

### Backend API Testing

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

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## License

This project is for educational purposes.

## Future Enhancements

- [ ] User authentication and authorization
- [ ] Payment integration
- [ ] Real-time trip tracking
- [ ] Driver assignment
- [ ] Rating and review system
- [ ] Email notifications
- [ ] Mobile app (React Native)
- [ ] Advanced search and filters
- [ ] Trip history analytics

