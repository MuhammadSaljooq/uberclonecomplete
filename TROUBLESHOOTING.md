# Troubleshooting Authentication Issues

## Common Issues and Solutions

### 1. "Registration failed" or "Login failed" Errors

#### Check Backend is Running
```bash
cd backend
mvn spring-boot:run
```
- Backend should be running on `http://localhost:8080`
- Check console for any error messages

#### Check Database Connection
- Verify MySQL is running: `brew services list` (macOS) or check MySQL service
- Verify database exists: `mysql -u root -e "USE ubermark; SHOW TABLES;"`
- Check `application.properties` has correct database credentials

#### Check Browser Console
- Open browser DevTools (F12)
- Go to Console tab
- Look for any error messages
- Check Network tab to see API request/response

#### Check Backend Logs
Look for these common errors in backend console:

**Database Connection Error:**
```
Communications link failure
```
**Solution:** Check MySQL is running and credentials are correct

**Table Doesn't Exist:**
```
Table 'ubermark.users' doesn't exist
```
**Solution:** Run database schema: `mysql -u root < database/schema.sql`

**CORS Error:**
```
Access to XMLHttpRequest blocked by CORS policy
```
**Solution:** Verify backend CORS configuration allows `http://localhost:3000`

### 2. Network/CORS Issues

**Symptoms:**
- Request fails immediately
- Console shows CORS error
- Network tab shows failed request

**Solutions:**
1. Verify backend is running on port 8080
2. Check `backend/src/main/resources/application.properties`:
   ```properties
   spring.web.cors.allowed-origins=http://localhost:3000
   ```
3. Restart backend after changing CORS config

### 3. Database Issues

**Check if users table exists:**
```sql
mysql -u root
USE ubermark;
SHOW TABLES;
DESCRIBE users;
```

**If tables don't exist, run:**
```bash
mysql -u root < database/schema.sql
```

**Or manually:**
```sql
mysql -u root
CREATE DATABASE IF NOT EXISTS ubermark;
USE ubermark;
-- Copy and paste content from database/schema.sql
```

### 4. JWT Token Issues

**Symptoms:**
- Login/register succeeds but can't access protected routes
- Token errors in console

**Check:**
- Verify JWT secret in `application.properties` is at least 32 characters
- Check token expiration (default 24 hours)

### 5. Password Validation Issues

**Requirements:**
- Minimum 6 characters
- Must match on registration (password and confirm password)

### 6. Frontend Proxy Issues

**Check `frontend/package.json`:**
```json
"proxy": "http://localhost:8080"
```

**If proxy doesn't work, update axios calls:**
```javascript
axios.post('http://localhost:8080/api/auth/login', ...)
```

## Debugging Steps

### Step 1: Check Backend Logs
```bash
cd backend
mvn spring-boot:run
```
Look for:
- "Started UbermarkApplication" - Backend started successfully
- Any red error messages
- Database connection messages

### Step 2: Test Backend Directly
```bash
# Test registration endpoint
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "password123",
    "firstName": "Test",
    "lastName": "User"
  }'

# Test login endpoint
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "password123"
  }'
```

### Step 3: Check Frontend Network Requests
1. Open browser DevTools (F12)
2. Go to Network tab
3. Try to register/login
4. Click on the `/api/auth/register` or `/api/auth/login` request
5. Check:
   - Request URL (should be `http://localhost:3000/api/auth/...`)
   - Request Payload (should have email, password, etc.)
   - Response Status (200 = success, 400/500 = error)
   - Response Body (check error message)

### Step 4: Check Database
```sql
mysql -u root
USE ubermark;
SELECT * FROM users;
```

## Quick Fixes

### Reset Everything
```bash
# Stop backend (Ctrl+C)

# Recreate database
mysql -u root -e "DROP DATABASE IF EXISTS ubermark;"
mysql -u root < database/schema.sql

# Restart backend
cd backend
mvn spring-boot:run

# Restart frontend (in new terminal)
cd frontend
npm start
```

### Clear Browser Storage
- Open DevTools (F12)
- Application tab > Local Storage
- Clear all entries
- Refresh page

## Still Having Issues?

1. **Check backend console** for detailed error messages
2. **Check browser console** for frontend errors
3. **Check Network tab** for failed requests
4. **Verify versions:**
   - Java 17+
   - Node.js 16+
   - MySQL 8.0+

## Common Error Messages

| Error | Cause | Solution |
|-------|-------|----------|
| "Email already registered" | User exists | Use different email or login instead |
| "Invalid email or password" | Wrong credentials | Check email/password |
| "Password must be at least 6 characters" | Password too short | Use longer password |
| "Table doesn't exist" | Database not initialized | Run schema.sql |
| "Connection refused" | Backend not running | Start backend server |
| CORS error | CORS misconfiguration | Check SecurityConfig.java |


