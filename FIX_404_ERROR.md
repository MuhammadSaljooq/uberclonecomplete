# Fixing 404 Error on Authentication Endpoints

## Problem
Getting 404 error when trying to register/login:
```
AxiosError: Request failed with status code 404
```

## Root Cause
The backend is running but Spring Boot controllers are not being registered. This usually happens when:
1. Backend wasn't compiled properly
2. Controllers have compilation errors
3. Backend needs to be restarted after code changes

## Solution

### Step 1: Stop the Backend
Press `Ctrl+C` in the terminal where backend is running

### Step 2: Clean and Rebuild
```bash
cd backend
mvn clean compile
```

Check for any compilation errors. If you see errors, fix them first.

### Step 3: Restart Backend
```bash
mvn spring-boot:run
```

**IMPORTANT:** Wait for this message:
```
Started UbermarkApplication in X.XXX seconds
```

### Step 4: Verify Endpoints
Run the check script:
```bash
./check-backend.sh
```

Or test manually:
```bash
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "test123",
    "firstName": "Test",
    "lastName": "User"
  }'
```

Expected responses:
- **201 Created** - Registration successful
- **400 Bad Request** - Validation error (email already exists, etc.)
- **404 Not Found** - Endpoint still not found (continue troubleshooting)

### Step 5: Check Backend Logs
When backend starts, you should see logs like:
```
Mapped "{[/api/auth/register],methods=[POST]}"
Mapped "{[/api/auth/login],methods=[POST]}"
```

If you DON'T see these, controllers aren't being registered.

## Alternative: Check for Compilation Errors

If rebuild doesn't work, check for errors:

```bash
cd backend
mvn clean install -X 2>&1 | grep -i error
```

Common issues:
- Missing dependencies
- Java version mismatch (need Java 17+)
- Import errors

## Still Not Working?

1. **Check Java version:**
   ```bash
   java -version
   ```
   Should be 17 or higher

2. **Check Maven version:**
   ```bash
   mvn -version
   ```

3. **Verify package structure:**
   - Main class: `com.ubermark.UbermarkApplication`
   - Controllers: `com.ubermark.controller.*`
   - All should be under `src/main/java/com/ubermark/`

4. **Check application.properties:**
   - File exists at: `backend/src/main/resources/application.properties`
   - Database connection is correct

5. **Try running with verbose logging:**
   ```bash
   cd backend
   mvn spring-boot:run -Dspring-boot.run.arguments="--debug"
   ```

## Quick Test After Restart

Once backend is restarted, test registration:
```bash
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "newuser@test.com",
    "password": "password123",
    "firstName": "New",
    "lastName": "User"
  }'
```

If you get a response (even an error about email existing), the endpoint is working!


