# Database Setup

## MySQL Database Configuration

### Prerequisites
- MySQL 8.0 or higher installed
- MySQL server running

### Setup Instructions

1. **Create Database**
   ```bash
   mysql -u root -p < schema.sql
   ```

2. **Or manually create database**
   ```sql
   CREATE DATABASE ubermark;
   USE ubermark;
   ```

3. **Update Backend Configuration**
   Edit `backend/src/main/resources/application.properties`:
   ```properties
   spring.datasource.username=your_username
   spring.datasource.password=your_password
   ```

### Database Schema

The `trips` table stores all trip booking information:
- `id`: Primary key (auto-increment)
- `pickup_location`: Pickup address
- `dropoff_location`: Drop-off address
- `trip_date`: Date of the trip
- `trip_time`: Time of the trip
- `vehicle_type`: Type of vehicle (standard, premium, xl)
- `passenger_count`: Number of passengers (1-8)
- `status`: Trip status (PENDING, CONFIRMED, COMPLETED, CANCELLED)
- `estimated_fare`: Estimated cost of the trip
- `created_at`: Timestamp when trip was created
- `updated_at`: Timestamp when trip was last updated

