#!/bin/bash

# UberMark AWS EC2 Deployment Script
# This script helps deploy the entire application to EC2

set -e

# Configuration - UPDATE THESE VALUES
EC2_HOST="54.87.135.51"
EC2_USER="ec2-user"  # Use "ubuntu" for Ubuntu instances
KEY_PATH="ubermark.pem"  # Key file in project root
APP_NAME="ubermark"
BACKEND_PORT=8080

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}UberMark EC2 Deployment Script${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# Check if configuration is set
if [ "$EC2_HOST" = "your-ec2-instance.amazonaws.com" ]; then
    echo -e "${RED}ERROR: Please update EC2_HOST, EC2_USER, and KEY_PATH in this script${NC}"
    exit 1
fi

# Step 1: Build Backend
echo -e "${YELLOW}[1/6] Building backend...${NC}"
cd backend
mvn clean package -DskipTests
if [ $? -ne 0 ]; then
    echo -e "${RED}Backend build failed!${NC}"
    exit 1
fi
cd ..
echo -e "${GREEN}✓ Backend built successfully${NC}"

# Step 2: Build Frontend
echo -e "${YELLOW}[2/6] Building frontend...${NC}"
cd frontend
npm install
npm run build
if [ $? -ne 0 ]; then
    echo -e "${RED}Frontend build failed!${NC}"
    exit 1
fi
cd ..
echo -e "${GREEN}✓ Frontend built successfully${NC}"

# Step 3: Create deployment package
echo -e "${YELLOW}[3/6] Creating deployment package...${NC}"
DEPLOY_DIR="deploy-package"
rm -rf $DEPLOY_DIR
mkdir -p $DEPLOY_DIR

# Copy backend JAR
cp backend/target/ubermark-backend-1.0.0.jar $DEPLOY_DIR/

# Copy frontend build
cp -r frontend/build $DEPLOY_DIR/frontend

# Copy deployment scripts
cp aws/ec2-setup-backend.sh $DEPLOY_DIR/
cp aws/ec2-setup-frontend.sh $DEPLOY_DIR/
cp aws/ec2-setup-nginx.sh $DEPLOY_DIR/

echo -e "${GREEN}✓ Deployment package created${NC}"

# Step 4: Transfer files to EC2
echo -e "${YELLOW}[4/6] Transferring files to EC2...${NC}"
scp -i $KEY_PATH -r $DEPLOY_DIR/* $EC2_USER@$EC2_HOST:/tmp/$APP_NAME/
if [ $? -ne 0 ]; then
    echo -e "${RED}File transfer failed!${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Files transferred${NC}"

# Step 5: Run setup scripts on EC2
echo -e "${YELLOW}[5/6] Running setup on EC2...${NC}"
ssh -i $KEY_PATH $EC2_USER@$EC2_HOST << 'ENDSSH'
    cd /tmp/ubermark
    
    # Make scripts executable
    chmod +x *.sh
    
    # Run backend setup
    echo "Setting up backend..."
    sudo ./ec2-setup-backend.sh
    
    # Run frontend setup
    echo "Setting up frontend..."
    sudo ./ec2-setup-frontend.sh
    
    # Setup Nginx
    echo "Setting up Nginx..."
    sudo ./ec2-setup-nginx.sh
    
    echo "Setup complete!"
ENDSSH

if [ $? -ne 0 ]; then
    echo -e "${RED}Setup failed!${NC}"
    exit 1
fi

# Step 6: Verify deployment
echo -e "${YELLOW}[6/6] Verifying deployment...${NC}"
sleep 5

# Test backend
BACKEND_RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://$EC2_HOST:$BACKEND_PORT/api/test || echo "000")
if [ "$BACKEND_RESPONSE" = "200" ] || [ "$BACKEND_RESPONSE" = "404" ]; then
    echo -e "${GREEN}✓ Backend is responding${NC}"
else
    echo -e "${YELLOW}⚠ Backend may not be running (HTTP $BACKEND_RESPONSE)${NC}"
fi

# Test frontend
FRONTEND_RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://$EC2_HOST/ || echo "000")
if [ "$FRONTEND_RESPONSE" = "200" ]; then
    echo -e "${GREEN}✓ Frontend is responding${NC}"
else
    echo -e "${YELLOW}⚠ Frontend may not be configured (HTTP $FRONTEND_RESPONSE)${NC}"
fi

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Deployment Complete!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo "Access your application at:"
echo "  Frontend: http://$EC2_HOST"
echo "  Backend API: http://$EC2_HOST/api"
echo ""
echo "Next steps:"
echo "  1. Configure database connection in /home/ec2-user/apps/ubermark-backend/application.properties"
echo "  2. Update CORS settings in application.properties"
echo "  3. Restart backend: sudo systemctl restart ubermark-backend"
echo "  4. Check logs: sudo journalctl -u ubermark-backend -f"
echo ""


