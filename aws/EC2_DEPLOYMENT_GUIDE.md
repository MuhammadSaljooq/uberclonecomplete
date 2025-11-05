# Complete AWS EC2 Deployment Guide

This guide will help you deploy the entire UberMark application (Frontend, Backend, and Database) to AWS EC2.

## Architecture Overview

```
Internet
    ↓
AWS EC2 Instance
    ├── Nginx (Port 80/443) → Serves React Frontend
    ├── Spring Boot Backend (Port 8080) → REST API
    └── MySQL Database (Port 3306) → Data Storage
```

## Prerequisites

1. **AWS Account** with EC2 access
2. **AWS CLI** installed and configured
3. **SSH Key Pair** for EC2 access
4. **Domain Name** (optional, for production)

## Step 1: Launch EC2 Instance

### 1.1 Create EC2 Instance

1. Go to [AWS EC2 Console](https://console.aws.amazon.com/ec2/)
2. Click **"Launch Instance"**
3. Configure:
   - **Name**: `ubermark-production`
   - **AMI**: Amazon Linux 2023 or Ubuntu 22.04 LTS
   - **Instance Type**: `t3.medium` (or `t3.small` for testing)
   - **Key Pair**: Select or create a new key pair
   - **Network Settings**: 
     - Create security group with these rules:
       - SSH (22) - Your IP
       - HTTP (80) - 0.0.0.0/0
       - HTTPS (443) - 0.0.0.0/0
       - Custom TCP (8080) - 127.0.0.1/32 (backend, localhost only)
       - MySQL (3306) - 127.0.0.1/32 (if using local MySQL)
   - **Storage**: 20 GB (minimum)

4. Click **"Launch Instance"**

### 1.2 Note Your Instance Details

- **Public IP**: `x.x.x.x`
- **Instance ID**: `i-xxxxxxxxxxxxx`
- **Key Pair**: `your-key.pem`

## Step 2: Connect to EC2 Instance

```bash
# Change permissions on key file
chmod 400 your-key.pem

# Connect to instance
ssh -i your-key.pem ec2-user@YOUR_PUBLIC_IP
# For Ubuntu, use: ssh -i your-key.pem ubuntu@YOUR_PUBLIC_IP
```

## Step 3: Setup EC2 Instance

Run the setup script on your EC2 instance:

```bash
# Download and run setup script
curl -o setup-ec2.sh https://raw.githubusercontent.com/your-repo/setup-ec2.sh
# Or create it locally and upload
```

Or manually install:

```bash
# Update system
sudo yum update -y  # Amazon Linux
# sudo apt update && sudo apt upgrade -y  # Ubuntu

# Install Java 17
sudo yum install java-17-amazon-corretto -y  # Amazon Linux
# sudo apt install openjdk-17-jdk -y  # Ubuntu

# Install MySQL
sudo yum install mysql -y  # Amazon Linux
# sudo apt install mysql-server -y  # Ubuntu

# Install Nginx
sudo yum install nginx -y  # Amazon Linux
# sudo apt install nginx -y  # Ubuntu

# Install Maven
sudo yum install maven -y  # Amazon Linux
# sudo apt install maven -y  # Ubuntu

# Install Node.js 18+
curl -fsSL https://rpm.nodesource.com/setup_18.x | sudo bash -  # Amazon Linux
sudo yum install -y nodejs
# For Ubuntu: curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
# sudo apt install -y nodejs

# Verify installations
java -version
mysql --version
nginx -v
mvn -version
node --version
npm --version
```

## Step 4: Setup MySQL Database

### Option A: MySQL on EC2 (Simple)

```bash
# Start MySQL
sudo systemctl start mysqld
sudo systemctl enable mysqld

# Secure MySQL (set root password)
sudo mysql_secure_installation

# Create database
mysql -u root -p
```

Then run:
```sql
CREATE DATABASE ubermark;
USE ubermark;
-- Copy and paste content from database/schema.sql
-- Exit MySQL
exit;
```

### Option B: AWS RDS (Recommended for Production)

1. Go to [AWS RDS Console](https://console.aws.amazon.com/rds/)
2. Create database:
   - Engine: MySQL 8.0
   - Template: Free tier (for testing)
   - Instance: db.t3.micro
   - Master username: `admin`
   - Master password: (choose strong password)
   - Public access: Yes (or configure VPC)
3. Note the endpoint: `your-db.xxxxx.us-east-1.rds.amazonaws.com`
4. Update security group to allow EC2 instance access

## Step 5: Deploy Backend

### 5.1 Build Backend Locally

```bash
cd backend
mvn clean package -DskipTests
```

This creates: `backend/target/ubermark-backend-1.0.0.jar`

### 5.2 Transfer to EC2

```bash
# From your local machine
scp -i your-key.pem backend/target/ubermark-backend-1.0.0.jar ec2-user@YOUR_PUBLIC_IP:/home/ec2-user/
scp -i your-key.pem backend/src/main/resources/application-production.properties ec2-user@YOUR_PUBLIC_IP:/home/ec2-user/
```

### 5.3 Configure Backend on EC2

```bash
# SSH into EC2
ssh -i your-key.pem ec2-user@YOUR_PUBLIC_IP

# Create app directory
mkdir -p /home/ec2-user/apps/ubermark-backend
mv /home/ec2-user/ubermark-backend-1.0.0.jar /home/ec2-user/apps/ubermark-backend/
mv /home/ec2-user/application-production.properties /home/ec2-user/apps/ubermark-backend/application.properties

# Edit application.properties
nano /home/ec2-user/apps/ubermark-backend/application.properties
```

Update these values:
```properties
# Database - use RDS endpoint or localhost
spring.datasource.url=jdbc:mysql://your-rds-endpoint:3306/ubermark
spring.datasource.username=admin
spring.datasource.password=your_password

# Server
server.port=8080

# CORS - use your domain or EC2 public IP
spring.web.cors.allowed-origins=http://YOUR_DOMAIN_OR_IP

# JWT
jwt.secret=your-secret-key-change-this-in-production
```

### 5.4 Create Systemd Service

```bash
sudo nano /etc/systemd/system/ubermark-backend.service
```

Add:
```ini
[Unit]
Description=UberMark Backend Service
After=network.target

[Service]
Type=simple
User=ec2-user
WorkingDirectory=/home/ec2-user/apps/ubermark-backend
ExecStart=/usr/bin/java -jar -Dspring.profiles.active=production ubermark-backend-1.0.0.jar
Restart=always
RestartSec=10
StandardOutput=syslog
StandardError=syslog
SyslogIdentifier=ubermark-backend

[Install]
WantedBy=multi-user.target
```

Enable and start:
```bash
sudo systemctl daemon-reload
sudo systemctl enable ubermark-backend
sudo systemctl start ubermark-backend
sudo systemctl status ubermark-backend
```

Check logs:
```bash
sudo journalctl -u ubermark-backend -f
```

## Step 6: Deploy Frontend

### 6.1 Build Frontend Locally

```bash
cd frontend

# Update API URL for production
# Edit src/context/AuthContext.js and components to use full URL
# Or use environment variables

npm install
npm run build
```

This creates `frontend/build/` directory.

### 6.2 Transfer to EC2

```bash
# From your local machine
scp -i your-key.pem -r frontend/build/* ec2-user@YOUR_PUBLIC_IP:/home/ec2-user/apps/ubermark-frontend/
```

### 6.3 Configure Nginx

```bash
# SSH into EC2
ssh -i your-key.pem ec2-user@YOUR_PUBLIC_IP

# Create frontend directory
sudo mkdir -p /var/www/ubermark

# Copy build files
sudo cp -r /home/ec2-user/apps/ubermark-frontend/* /var/www/ubermark/
sudo chown -R nginx:nginx /var/www/ubermark

# Create Nginx config
sudo nano /etc/nginx/conf.d/ubermark.conf
```

Add this configuration:
```nginx
server {
    listen 80;
    server_name YOUR_DOMAIN_OR_EC2_IP;

    root /var/www/ubermark;
    index index.html;

    # Serve React app
    location / {
        try_files $uri $uri/ /index.html;
    }

    # Proxy API requests to backend
    location /api {
        proxy_pass http://localhost:8080;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
    }

    # Security headers
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;
}
```

Enable and start Nginx:
```bash
sudo systemctl enable nginx
sudo systemctl start nginx
sudo systemctl status nginx
```

## Step 7: Update Frontend for Production

Update frontend to use production API URL:

### Option A: Update Axios Base URL

Create `frontend/src/config.js`:
```javascript
const API_BASE_URL = process.env.REACT_APP_API_URL || 'http://YOUR_EC2_IP:8080';

export default API_BASE_URL;
```

Update `frontend/src/context/AuthContext.js`:
```javascript
import axios from 'axios';
import API_BASE_URL from './config';

axios.defaults.baseURL = API_BASE_URL;
```

### Option B: Update CORS in Backend

Make sure backend allows your domain/IP in `application.properties`:
```properties
spring.web.cors.allowed-origins=http://YOUR_DOMAIN_OR_IP,http://localhost:3000
```

## Step 8: Setup SSL/HTTPS (Optional but Recommended)

### Using Let's Encrypt (Free)

```bash
# Install Certbot
sudo yum install certbot python3-certbot-nginx -y  # Amazon Linux
# sudo apt install certbot python3-certbot-nginx -y  # Ubuntu

# Get certificate (replace with your domain)
sudo certbot --nginx -d yourdomain.com

# Auto-renewal
sudo certbot renew --dry-run
```

## Step 9: Firewall Configuration

```bash
# Allow HTTP/HTTPS
sudo firewall-cmd --permanent --add-service=http
sudo firewall-cmd --permanent --add-service=https
sudo firewall-cmd --reload

# Or for Ubuntu
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw reload
```

## Step 10: Test Deployment

1. **Test Backend:**
   ```bash
   curl http://localhost:8080/api/test
   ```

2. **Test Frontend:**
   Open browser: `http://YOUR_EC2_IP`

3. **Test API:**
   ```bash
   curl http://YOUR_EC2_IP/api/test
   ```

## Troubleshooting

### Backend Not Starting
```bash
# Check logs
sudo journalctl -u ubermark-backend -n 50

# Check if port is in use
sudo netstat -tulpn | grep 8080

# Restart service
sudo systemctl restart ubermark-backend
```

### Frontend Not Loading
```bash
# Check Nginx logs
sudo tail -f /var/log/nginx/error.log

# Check Nginx config
sudo nginx -t

# Restart Nginx
sudo systemctl restart nginx
```

### Database Connection Issues
```bash
# Test MySQL connection
mysql -h your-rds-endpoint -u admin -p

# Check backend logs for connection errors
sudo journalctl -u ubermark-backend | grep -i mysql
```

## Security Checklist

- [ ] Change default passwords
- [ ] Restrict SSH access to your IP
- [ ] Enable HTTPS/SSL
- [ ] Configure security groups properly
- [ ] Use RDS instead of local MySQL for production
- [ ] Set up CloudWatch monitoring
- [ ] Configure automated backups
- [ ] Use environment variables for secrets
- [ ] Set up firewall rules
- [ ] Enable AWS WAF (optional)

## Cost Estimation

**EC2 Instance (t3.medium):**
- ~$30/month (on-demand)
- ~$15/month (reserved, 1-year)

**RDS (db.t3.micro):**
- Free tier eligible (first year)
- ~$15/month (after free tier)

**Data Transfer:**
- First 100 GB/month free
- ~$0.09/GB after

**Total: ~$30-45/month** (without free tier)

## Next Steps

1. Set up automated deployments with CI/CD
2. Configure CloudWatch for monitoring
3. Set up automated backups
4. Configure Auto Scaling (if needed)
5. Set up CDN with CloudFront (optional)

## Quick Deployment Script

See `deploy-to-ec2.sh` for automated deployment script.

