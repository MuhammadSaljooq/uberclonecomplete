#!/bin/bash

# MySQL Connection Test Script
# This script helps you find the correct MySQL credentials

echo "=========================================="
echo "MySQL Connection Test for UberMark"
echo "=========================================="
echo ""

# Test 1: Try connecting without password
echo "Test 1: Trying to connect without password..."
if mysql -u root -e "SELECT 1;" 2>/dev/null; then
    echo "✓ SUCCESS: MySQL root user has no password"
    echo ""
    echo "Update backend/src/main/resources/application.properties:"
    echo "  spring.datasource.password="
    exit 0
fi

# Test 2: Try with common passwords
echo "Test 2: Trying common passwords..."
for password in "root" "password" "admin" ""; do
    if mysql -u root -p"$password" -e "SELECT 1;" 2>/dev/null; then
        echo "✓ SUCCESS: Found password!"
        echo ""
        echo "Update backend/src/main/resources/application.properties:"
        echo "  spring.datasource.password=$password"
        exit 0
    fi
done

# If all tests fail
echo "✗ Could not connect with common passwords"
echo ""
echo "Please try one of these options:"
echo ""
echo "Option 1: Enter your MySQL password manually"
echo "  mysql -u root -p"
echo "  (This will prompt for password)"
echo ""
echo "Option 2: Create a new MySQL user for the app"
echo "  mysql -u root -p"
echo "  CREATE USER 'ubermark'@'localhost' IDENTIFIED BY 'ubermark123';"
echo "  GRANT ALL PRIVILEGES ON ubermark.* TO 'ubermark'@'localhost';"
echo "  FLUSH PRIVILEGES;"
echo ""
echo "Then update application.properties:"
echo "  spring.datasource.username=ubermark"
echo "  spring.datasource.password=ubermark123"
echo ""
echo "See database/SETUP.md for more details"

