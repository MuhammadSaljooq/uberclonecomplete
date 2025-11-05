#!/bin/bash

echo "=========================================="
echo "Backend Status Check"
echo "=========================================="
echo ""

# Check if port 8080 is in use
echo "1. Checking if port 8080 is in use..."
if lsof -Pi :8080 -sTCP:LISTEN -t >/dev/null 2>&1 ; then
    echo "   ✓ Port 8080 is in use"
    PID=$(lsof -Pi :8080 -sTCP:LISTEN -t)
    echo "   Process ID: $PID"
else
    echo "   ✗ Port 8080 is NOT in use"
    echo "   → Backend is not running!"
    exit 1
fi

# Check if backend responds
echo ""
echo "2. Testing backend response..."
RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/)
if [ "$RESPONSE" = "404" ] || [ "$RESPONSE" = "200" ] || [ "$RESPONSE" = "401" ]; then
    echo "   ✓ Backend is responding (HTTP $RESPONSE)"
else
    echo "   ✗ Backend not responding properly"
    exit 1
fi

# Test auth endpoint
echo ""
echo "3. Testing /api/auth/register endpoint..."
AUTH_RESPONSE=$(curl -s -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"test@test.com","password":"test123","firstName":"Test","lastName":"User"}' \
  -w "\nHTTP_CODE:%{http_code}")

HTTP_CODE=$(echo "$AUTH_RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
BODY=$(echo "$AUTH_RESPONSE" | grep -v "HTTP_CODE")

if [ "$HTTP_CODE" = "201" ] || [ "$HTTP_CODE" = "400" ]; then
    echo "   ✓ Endpoint exists and responds (HTTP $HTTP_CODE)"
    echo "   Response: $BODY"
elif [ "$HTTP_CODE" = "404" ]; then
    echo "   ✗ Endpoint NOT FOUND (404)"
    echo "   → Controllers are not being registered!"
    echo ""
    echo "   SOLUTION:"
    echo "   1. Stop the backend (Ctrl+C)"
    echo "   2. Rebuild: cd backend && mvn clean compile"
    echo "   3. Restart: mvn spring-boot:run"
    echo "   4. Wait for 'Started UbermarkApplication' message"
else
    echo "   ? Unexpected response (HTTP $HTTP_CODE)"
    echo "   Response: $BODY"
fi

echo ""
echo "=========================================="


