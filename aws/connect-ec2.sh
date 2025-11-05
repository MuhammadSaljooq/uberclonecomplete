#!/bin/bash

# EC2 Connection Helper Script
# Update the variables below with your details

EC2_IP="54.87.135.51"
EC2_USER="ec2-user"  # Change to "ubuntu" if using Ubuntu
KEY_FILE="${1:-~/.ssh/ubermark-key.pem}"  # Pass key file as argument or use default

echo "=========================================="
echo "Connecting to EC2 Instance"
echo "=========================================="
echo ""
echo "EC2 IP: $EC2_IP"
echo "User: $EC2_USER"
echo "Key: $KEY_FILE"
echo ""

# Check if key file exists
if [ ! -f "$KEY_FILE" ]; then
    echo "❌ Key file not found: $KEY_FILE"
    echo ""
    echo "Please provide your SSH key file:"
    echo "  Usage: ./connect-ec2.sh ~/path/to/your-key.pem"
    echo ""
    echo "Or update KEY_FILE in this script"
    exit 1
fi

# Set correct permissions
chmod 400 "$KEY_FILE" 2>/dev/null || echo "Note: Could not set key permissions"

# Test connection
echo "Testing connection..."
if ping -c 1 -W 2 $EC2_IP > /dev/null 2>&1; then
    echo "✓ EC2 instance is reachable"
else
    echo "⚠ Cannot ping EC2 instance (may be normal if ICMP is disabled)"
fi

echo ""
echo "Connecting to EC2..."
echo "If this is your first time, type 'yes' when prompted"
echo ""

# Connect via SSH
ssh -i "$KEY_FILE" $EC2_USER@$EC2_IP

