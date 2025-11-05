# MySQL Database Setup Guide

## Common MySQL Access Issues

### Error: Access denied for user 'root'@'localhost'

This error occurs when the MySQL password doesn't match what's configured in `application.properties`.

## Solution Options

### Option 1: Update application.properties with your MySQL password

1. Edit `backend/src/main/resources/application.properties`
2. Update these lines:
   ```properties
   spring.datasource.username=root
   spring.datasource.password=YOUR_ACTUAL_PASSWORD
   ```

### Option 2: Find your MySQL root password

If you installed MySQL via Homebrew, the password might be empty or stored in a specific location:

```bash
# Try connecting without password
mysql -u root

# If that works, update application.properties password to empty string:
spring.datasource.password=
```

### Option 3: Reset MySQL root password

If you've forgotten your password:

**On macOS (Homebrew):**

1. Stop MySQL:
   ```bash
   brew services stop mysql
   ```

2. Start MySQL in safe mode:
   ```bash
   mysqld_safe --skip-grant-tables &
   ```

3. Connect without password:
   ```bash
   mysql -u root
   ```

4. Reset password:
   ```sql
   USE mysql;
   UPDATE user SET authentication_string=PASSWORD('newpassword') WHERE User='root';
   FLUSH PRIVILEGES;
   EXIT;
   ```

5. Restart MySQL:
   ```bash
   brew services restart mysql
   ```

### Option 4: Create a new MySQL user for the application

```sql
mysql -u root -p

CREATE USER 'ubermark'@'localhost' IDENTIFIED BY 'ubermark123';
GRANT ALL PRIVILEGES ON ubermark.* TO 'ubermark'@'localhost';
FLUSH PRIVILEGES;
EXIT;
```

Then update `application.properties`:
```properties
spring.datasource.username=ubermark
spring.datasource.password=ubermark123
```

## Quick Test

Test your MySQL connection:

```bash
mysql -u root -p
# Enter your password when prompted

# Then create the database:
CREATE DATABASE IF NOT EXISTS ubermark;
USE ubermark;
SHOW TABLES;
```

If this works, use the same credentials in `application.properties`.

