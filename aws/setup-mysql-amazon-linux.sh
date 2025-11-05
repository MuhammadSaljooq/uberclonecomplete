#!/bin/bash

# MySQL Setup for Amazon Linux 2023
# Run this on EC2 instance

set -e

echo "Setting up MySQL on Amazon Linux 2023..."

# Install MySQL 8.0 from Amazon Linux Extras
sudo amazon-linux-extras install mysql8.0 -y

# Start MySQL
sudo systemctl start mysqld
sudo systemctl enable mysqld

# Get temporary root password
TEMP_PASSWORD=$(sudo grep 'temporary password' /var/log/mysqld.log | awk '{print $NF}' | tail -1)

echo "MySQL installed and started"
echo "Temporary root password: $TEMP_PASSWORD"
echo ""
echo "Next steps:"
echo "1. Login: mysql -u root -p"
echo "2. Change password: ALTER USER 'root'@'localhost' IDENTIFIED BY 'YourNewPassword';"
echo "3. Create database: CREATE DATABASE ubermark;"
echo "4. Run schema: mysql -u root -p ubermark < /tmp/schema.sql"

