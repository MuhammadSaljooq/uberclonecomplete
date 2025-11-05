#!/bin/bash

# Quick Deploy Script - Simplified version
# Update the variables below and run

EC2_IP="YOUR_EC2_PUBLIC_IP"
KEY_FILE="~/.ssh/your-key.pem"
EC2_USER="ec2-user"  # Use "ubuntu" for Ubuntu

echo "Building application..."
cd backend && mvn clean package -DskipTests && cd ..
cd frontend && npm run build && cd ..

echo "Uploading files..."
scp -i $KEY_FILE backend/target/ubermark-backend-1.0.0.jar $EC2_USER@$EC2_IP:/tmp/
scp -i $KEY_FILE -r frontend/build/* $EC2_USER@$EC2_IP:/tmp/frontend/

echo "Setting up on server..."
ssh -i $KEY_FILE $EC2_USER@$EC2_IP << 'ENDSSH'
    # Stop existing service
    sudo systemctl stop ubermark-backend 2>/dev/null || true
    
    # Setup backend
    sudo mkdir -p /home/ec2-user/apps/ubermark-backend
    sudo mv /tmp/ubermark-backend-1.0.0.jar /home/ec2-user/apps/ubermark-backend/
    sudo chown ec2-user:ec2-user /home/ec2-user/apps/ubermark-backend/*.jar
    
    # Setup frontend
    sudo rm -rf /var/www/ubermark/*
    sudo cp -r /tmp/frontend/* /var/www/ubermark/
    sudo chown -R nginx:nginx /var/www/ubermark
    
    # Restart services
    sudo systemctl start ubermark-backend
    sudo systemctl restart nginx
    
    echo "Deployment complete!"
ENDSSH

echo "Done! Check http://$EC2_IP"


