# Connect to Your EC2 Instance - Quick Guide

Your EC2 IP: **54.87.135.51**

## Step 1: Find Your SSH Key

Your SSH key file (`.pem` file) should be:
- In your Downloads folder: `~/Downloads/ubermark-key.pem`
- Or wherever you saved it when creating the EC2 instance

## Step 2: Connect via SSH

### Option A: Use the Connection Script

```bash
# Make sure you have your key file path
./aws/connect-ec2.sh ~/Downloads/your-key-file.pem
```

### Option B: Manual Connection

```bash
# Set key permissions
chmod 400 ~/Downloads/your-key-file.pem

# Connect (Amazon Linux)
ssh -i ~/Downloads/your-key-file.pem ec2-user@54.87.135.51

# Or if using Ubuntu
ssh -i ~/Downloads/your-key-file.pem ubuntu@54.87.135.51
```

## Step 3: Setup EC2 Instance

Once connected, run the setup script:

### Option A: Automated Setup (Recommended)

From your local machine, run:
```bash
./aws/setup-my-ec2.sh ~/Downloads/your-key-file.pem
```

This will:
- Upload setup scripts
- Install all required software (Java, MySQL, Nginx, Node.js, Maven)
- Setup directories

### Option B: Manual Setup

Once SSH'd into EC2, run:
```bash
# Download and run setup script
curl -o setup.sh https://raw.githubusercontent.com/your-repo/ec2-initial-setup.sh
# Or copy the content from aws/ec2-initial-setup.sh

bash setup.sh
```

Or install manually:
```bash
# Update system
sudo yum update -y

# Install Java 17
sudo yum install java-17-amazon-corretto -y

# Install MySQL
sudo yum install mysql -y

# Install Nginx
sudo yum install nginx -y

# Install Maven
sudo yum install maven -y

# Install Node.js 18
curl -fsSL https://rpm.nodesource.com/setup_18.x | sudo bash -
sudo yum install -y nodejs

# Verify
java -version
node --version
```

## Step 4: Setup Database

```bash
# Start MySQL
sudo systemctl start mysqld
sudo systemctl enable mysqld

# Secure MySQL
sudo mysql_secure_installation

# Create database
mysql -u root -p
```

In MySQL:
```sql
CREATE DATABASE ubermark;
USE ubermark;
-- Then paste content from database/schema.sql
EXIT;
```

## Step 5: Deploy Application

Update `aws/deploy-to-ec2.sh` with your key path, then:

```bash
./aws/deploy-to-ec2.sh
```

## Troubleshooting Connection

### "Permission denied (publickey)"
- Check key file permissions: `chmod 400 your-key.pem`
- Verify you're using correct username: `ec2-user` (Amazon Linux) or `ubuntu` (Ubuntu)
- Make sure you're using the correct key file

### "Connection timed out"
- Check security group allows SSH (port 22) from your IP
- Verify instance is running in AWS Console
- Check if you're behind a firewall/VPN

### Find Your Key File
If you don't remember where your key is:
```bash
# Search for .pem files
find ~ -name "*.pem" -type f 2>/dev/null

# Or check Downloads
ls ~/Downloads/*.pem
```

## Quick Commands Reference

```bash
# Connect
ssh -i ~/path/to/key.pem ec2-user@54.87.135.51

# Upload file
scp -i ~/path/to/key.pem file.txt ec2-user@54.87.135.51:/tmp/

# Download file
scp -i ~/path/to/key.pem ec2-user@54.87.135.51:/path/to/file.txt ./

# Run command remotely
ssh -i ~/path/to/key.pem ec2-user@54.87.135.51 "command here"
```

## After Connection

Once you're connected and setup is complete, you can:
1. Deploy backend: Upload JAR file
2. Deploy frontend: Upload React build
3. Configure Nginx: Setup reverse proxy
4. Start services: Enable auto-start

See `aws/EC2_DEPLOYMENT_GUIDE.md` for complete deployment steps.

