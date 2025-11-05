#!/bin/bash

# AWS EC2 Deployment Script for UberMark Backend
# This script helps deploy the Spring Boot application to an EC2 instance

echo "Starting UberMark Backend Deployment to EC2..."

# Configuration - Update these values
EC2_HOST="your-ec2-instance.amazonaws.com"
EC2_USER="ec2-user"
KEY_PATH="~/.ssh/your-key.pem"
APP_NAME="ubermark-backend"
JAR_FILE="backend/target/ubermark-backend-1.0.0.jar"

# Build the application
echo "Building Spring Boot application..."
cd backend
mvn clean package -DskipTests
cd ..

# Copy JAR to EC2
echo "Copying JAR file to EC2 instance..."
scp -i $KEY_PATH $JAR_FILE $EC2_USER@$EC2_HOST:/home/$EC2_USER/

# Create deployment script on EC2
echo "Creating deployment script on EC2..."
ssh -i $KEY_PATH $EC2_USER@$EC2_HOST << 'ENDSSH'
    # Stop existing application
    pkill -f ubermark-backend || true
    
    # Create app directory
    mkdir -p /home/ec2-user/apps/ubermark
    
    # Move JAR file
    mv /home/ec2-user/ubermark-backend-1.0.0.jar /home/ec2-user/apps/ubermark/
    
    # Create application.properties if needed
    # Update database connection details for production
    
    # Start application
    cd /home/ec2-user/apps/ubermark
    nohup java -jar -Dspring.profiles.active=production ubermark-backend-1.0.0.jar > app.log 2>&1 &
    
    echo "Application started. Check app.log for logs."
ENDSSH

echo "Deployment completed!"

