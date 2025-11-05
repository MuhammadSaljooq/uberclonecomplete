#!/bin/bash

# Initial EC2 Setup Script
# Run this ONCE on a fresh EC2 instance
# Run with: bash ec2-initial-setup.sh

set -e

echo "=========================================="
echo "UberMark EC2 Initial Setup"
echo "=========================================="
echo ""

# Detect OS
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$ID
else
    echo "Cannot detect OS. Exiting."
    exit 1
fi

echo "Detected OS: $OS"
echo ""

# Update system
echo "[1/7] Updating system packages..."
if [ "$OS" = "amzn" ] || [ "$OS" = "rhel" ]; then
    sudo yum update -y
elif [ "$OS" = "ubuntu" ] || [ "$OS" = "debian" ]; then
    sudo apt update && sudo apt upgrade -y
fi
echo "✓ System updated"
echo ""

# Install Java 17
echo "[2/7] Installing Java 17..."
if [ "$OS" = "amzn" ] || [ "$OS" = "rhel" ]; then
    sudo yum install java-17-amazon-corretto -y
elif [ "$OS" = "ubuntu" ] || [ "$OS" = "debian" ]; then
    sudo apt install openjdk-17-jdk -y
fi
echo "✓ Java installed"
java -version
echo ""

# Install MySQL Client
echo "[3/7] Installing MySQL..."
if [ "$OS" = "amzn" ] || [ "$OS" = "rhel" ]; then
    sudo yum install mysql -y
elif [ "$OS" = "ubuntu" ] || [ "$OS" = "debian" ]; then
    sudo apt install mysql-client -y
fi
echo "✓ MySQL client installed"
mysql --version
echo ""

# Install Nginx
echo "[4/7] Installing Nginx..."
if [ "$OS" = "amzn" ] || [ "$OS" = "rhel" ]; then
    sudo yum install nginx -y
elif [ "$OS" = "ubuntu" ] || [ "$OS" = "debian" ]; then
    sudo apt install nginx -y
fi
echo "✓ Nginx installed"
nginx -v
echo ""

# Install Maven
echo "[5/7] Installing Maven..."
if [ "$OS" = "amzn" ] || [ "$OS" = "rhel" ]; then
    sudo yum install maven -y
elif [ "$OS" = "ubuntu" ] || [ "$OS" = "debian" ]; then
    sudo apt install maven -y
fi
echo "✓ Maven installed"
mvn -version
echo ""

# Install Node.js 18
echo "[6/7] Installing Node.js 18..."
if [ "$OS" = "amzn" ] || [ "$OS" = "rhel" ]; then
    curl -fsSL https://rpm.nodesource.com/setup_18.x | sudo bash -
    sudo yum install -y nodejs
elif [ "$OS" = "ubuntu" ] || [ "$OS" = "debian" ]; then
    curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
    sudo apt install -y nodejs
fi
echo "✓ Node.js installed"
node --version
npm --version
echo ""

# Create app directories
echo "[7/7] Creating application directories..."
mkdir -p /home/ec2-user/apps/ubermark-backend
mkdir -p /home/ec2-user/apps/ubermark-frontend
echo "✓ Directories created"
echo ""

# Setup firewall (if needed)
echo "Configuring firewall..."
if command -v firewall-cmd &> /dev/null; then
    sudo firewall-cmd --permanent --add-service=http
    sudo firewall-cmd --permanent --add-service=https
    sudo firewall-cmd --reload
    echo "✓ Firewall configured (firewalld)"
elif command -v ufw &> /dev/null; then
    sudo ufw allow 80/tcp
    sudo ufw allow 443/tcp
    sudo ufw --force enable
    echo "✓ Firewall configured (ufw)"
fi
echo ""

echo "=========================================="
echo "Setup Complete!"
echo "=========================================="
echo ""
echo "Installed software:"
echo "  ✓ Java 17"
echo "  ✓ MySQL Client"
echo "  ✓ Nginx"
echo "  ✓ Maven"
echo "  ✓ Node.js $(node --version)"
echo ""
echo "Next steps:"
echo "  1. Setup MySQL database (local or RDS)"
echo "  2. Deploy your application"
echo "  3. Configure Nginx"
echo ""
echo "To setup MySQL locally:"
echo "  sudo systemctl start mysqld  # Amazon Linux"
echo "  sudo systemctl start mysql   # Ubuntu"
echo "  sudo mysql_secure_installation"
echo ""

