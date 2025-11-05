#!/bin/bash

# Backend Setup Script for EC2
# Run this script on the EC2 instance with sudo

set -e

APP_NAME="ubermark-backend"
APP_DIR="/home/ec2-user/apps/$APP_NAME"
JAR_FILE="ubermark-backend-1.0.0.jar"
SERVICE_USER="ec2-user"

echo "Setting up UberMark Backend..."

# Create app directory
mkdir -p $APP_DIR

# Move JAR file
if [ -f "/tmp/ubermark/$JAR_FILE" ]; then
    cp /tmp/ubermark/$JAR_FILE $APP_DIR/
    chown $SERVICE_USER:$SERVICE_USER $APP_DIR/$JAR_FILE
    echo "✓ JAR file copied"
else
    echo "Error: JAR file not found!"
    exit 1
fi

# Copy application.properties if exists
if [ -f "/tmp/ubermark/application.properties" ]; then
    cp /tmp/ubermark/application.properties $APP_DIR/
    chown $SERVICE_USER:$SERVICE_USER $APP_DIR/application.properties
    echo "✓ Configuration file copied"
fi

# Create systemd service file
cat > /etc/systemd/system/$APP_NAME.service << EOF
[Unit]
Description=UberMark Backend Service
After=network.target

[Service]
Type=simple
User=$SERVICE_USER
WorkingDirectory=$APP_DIR
ExecStart=/usr/bin/java -jar -Dspring.profiles.active=production $JAR_FILE
Restart=always
RestartSec=10
StandardOutput=syslog
StandardError=syslog
SyslogIdentifier=$APP_NAME
Environment="JAVA_HOME=/usr/lib/jvm/java-17-amazon-corretto"

[Install]
WantedBy=multi-user.target
EOF

# Reload systemd and enable service
systemctl daemon-reload
systemctl enable $APP_NAME

echo "✓ Backend service configured"
echo ""
echo "Next steps:"
echo "  1. Edit application.properties: nano $APP_DIR/application.properties"
echo "  2. Update database connection details"
echo "  3. Start service: sudo systemctl start $APP_NAME"
echo "  4. Check status: sudo systemctl status $APP_NAME"
echo "  5. View logs: sudo journalctl -u $APP_NAME -f"


