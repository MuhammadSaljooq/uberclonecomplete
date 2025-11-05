#!/bin/bash

# Complete Setup Script for Your EC2 Instance
# This script will be uploaded and run ON the EC2 instance

set -e

EC2_IP="54.87.135.51"
EC2_USER="ec2-user"  # Change to "ubuntu" if using Ubuntu
KEY_FILE="${1:-~/.ssh/ubermark-key.pem}"

echo "=========================================="
echo "UberMark EC2 Complete Setup"
echo "=========================================="
echo ""

# Step 1: Upload setup script to EC2
echo "[1/3] Uploading setup script to EC2..."
scp -i "$KEY_FILE" aws/ec2-initial-setup.sh $EC2_USER@$EC2_IP:/tmp/

# Step 2: Upload database schema
echo "[2/3] Uploading database schema..."
scp -i "$KEY_FILE" database/schema.sql $EC2_USER@$EC2_IP:/tmp/

# Step 3: Run setup on EC2
echo "[3/3] Running setup on EC2..."
echo ""
echo "This will install all required software."
echo "Please wait..."
echo ""

ssh -i "$KEY_FILE" $EC2_USER@$EC2_IP << 'ENDSSH'
    echo "Starting EC2 setup..."
    
    # Make setup script executable
    chmod +x /tmp/ec2-initial-setup.sh
    
    # Run setup
    sudo bash /tmp/ec2-initial-setup.sh
    
    echo ""
    echo "=========================================="
    echo "Setup Complete!"
    echo "=========================================="
    echo ""
    echo "Next steps:"
    echo "  1. Setup MySQL database"
    echo "  2. Deploy your application"
    echo ""
    echo "To setup MySQL:"
    echo "  sudo systemctl start mysqld"
    echo "  sudo mysql_secure_installation"
    echo "  mysql -u root -p"
    echo "  CREATE DATABASE ubermark;"
    echo ""
ENDSSH

echo ""
echo "✓ Setup complete!"
echo ""
echo "Your EC2 instance at $EC2_IP is now ready for deployment."
echo ""
echo "Next: Run deployment script:"
echo "  ./aws/deploy-to-ec2.sh"

