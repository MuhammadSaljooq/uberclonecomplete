#!/bin/bash

# Frontend Setup Script for EC2
# Run this script on the EC2 instance with sudo

set -e

FRONTEND_DIR="/var/www/ubermark"
BUILD_DIR="/tmp/ubermark/frontend"

echo "Setting up UberMark Frontend..."

# Create frontend directory
mkdir -p $FRONTEND_DIR

# Copy build files
if [ -d "$BUILD_DIR" ]; then
    cp -r $BUILD_DIR/* $FRONTEND_DIR/
    chown -R nginx:nginx $FRONTEND_DIR
    chmod -R 755 $FRONTEND_DIR
    echo "✓ Frontend files copied"
else
    echo "Error: Frontend build directory not found!"
    exit 1
fi

echo "✓ Frontend setup complete"


