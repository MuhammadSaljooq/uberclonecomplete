#!/bin/bash

echo "=========================================="
echo "UberMark Authentication Diagnostic Test"
echo "=========================================="
echo ""

# Check if backend is running
echo "1. Checking if backend is running..."
if curl -s http://localhost:8080/api/auth/login > /dev/null 2>&1; then
    echo "   ✓ Backend is running on port 8080"
else
    echo "   ✗ Backend is NOT running!"
    echo "   → Start backend: cd backend && mvn spring-boot:run"
    exit 1
fi

# Check database
echo ""
echo "2. Checking database..."
if mysql -u root -e "USE ubermark;" 2>/dev/null; then
    echo "   ✓ Database 'ubermark' exists"
    
    # Check if users table exists
    if mysql -u root -e "USE ubermark; DESCRIBE users;" 2>/dev/null | grep -q "email"; then
        echo "   ✓ Users table exists"
    else
        echo "   ✗ Users table doesn't exist!"
        echo "   → Run: mysql -u root < database/schema.sql"
    fi
else
    echo "   ✗ Database 'ubermark' doesn't exist!"
    echo "   → Run: mysql -u root < database/schema.sql"
fi

# Test registration endpoint
echo ""
echo "3. Testing registration endpoint..."
REGISTER_RESPONSE=$(curl -s -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "test123",
    "firstName": "Test",
    "lastName": "User"
  }')

if echo "$REGISTER_RESPONSE" | grep -q "token"; then
    echo "   ✓ Registration endpoint works!"
elif echo "$REGISTER_RESPONSE" | grep -q "already registered"; then
    echo "   ⚠ Test user already exists (this is OK)"
else
    echo "   ✗ Registration failed!"
    echo "   Response: $REGISTER_RESPONSE"
fi

# Test login endpoint
echo ""
echo "4. Testing login endpoint..."
LOGIN_RESPONSE=$(curl -s -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "test123"
  }')

if echo "$LOGIN_RESPONSE" | grep -q "token"; then
    echo "   ✓ Login endpoint works!"
else
    echo "   ✗ Login failed!"
    echo "   Response: $LOGIN_RESPONSE"
fi

echo ""
echo "=========================================="
echo "Diagnostic complete!"
echo "=========================================="
echo ""
echo "If tests failed, check:"
echo "1. Backend logs for detailed errors"
echo "2. Database connection in application.properties"
echo "3. See TROUBLESHOOTING.md for more help"


