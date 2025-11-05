# AWS EC2 Setup Guide - Step by Step

This guide will walk you through setting up an EC2 instance from scratch for deploying UberMark.

## Prerequisites

- AWS Account (create one at https://aws.amazon.com if you don't have one)
- Credit card (required even for free tier)

## Step 1: Sign In to AWS Console

1. Go to [AWS Console](https://console.aws.amazon.com/)
2. Sign in with your AWS account
3. Select a region (choose closest to you, e.g., `us-east-1`)

## Step 2: Launch EC2 Instance

### 2.1 Navigate to EC2

1. In the AWS Console search bar, type **"EC2"**
2. Click on **"EC2"** service
3. You'll see the EC2 Dashboard

### 2.2 Launch Instance

1. Click the big orange button **"Launch Instance"** (or click "Instances" → "Launch Instance")

### 2.3 Configure Instance

#### Name and Tags
- **Name**: `ubermark-production` (or any name you like)

#### Application and OS Images (Amazon Machine Image - AMI)
- Choose: **Amazon Linux 2023 AMI** (recommended)
  - Or **Ubuntu Server 22.04 LTS** (if you prefer Ubuntu)
- **Free tier eligible** should be visible

#### Instance Type
- Select: **t3.micro** (Free tier eligible) or **t3.small** (better performance, ~$15/month)
- For production, **t3.medium** is recommended (~$30/month)

#### Key Pair (Login)
1. Click **"Create new key pair"**
2. **Key pair name**: `ubermark-key` (or any name)
3. **Key pair type**: RSA
4. **Private key file format**: `.pem` (for Mac/Linux) or `.ppk` (for Windows with PuTTY)
5. Click **"Create key pair"**
6. **IMPORTANT**: The `.pem` file will download automatically - **SAVE IT SAFELY!**
   - On Mac/Linux: Save to `~/.ssh/ubermark-key.pem`
   - You won't be able to download it again!

#### Network Settings
1. Click **"Edit"** to configure security group
2. **Security group name**: `ubermark-sg`
3. **Description**: Security group for UberMark application

4. **Add Inbound Rules**:
   - **Rule 1**: SSH
     - Type: SSH
     - Source: My IP (or Custom: `0.0.0.0/0` for testing, but less secure)
     - Description: SSH access
   
   - **Rule 2**: HTTP
     - Type: HTTP
     - Source: `0.0.0.0/0` (allow from anywhere)
     - Description: Web access
   
   - **Rule 3**: HTTPS
     - Type: HTTPS
     - Source: `0.0.0.0/0`
     - Description: Secure web access

5. **Outbound Rules**: Leave default (allow all)

#### Configure Storage
- **Size**: 20 GB (or more for production)
- **Volume Type**: gp3 (default, free tier eligible up to 30 GB)

#### Advanced Details (Optional)
- Leave defaults for now

### 2.4 Launch Instance

1. Review your settings
2. Click **"Launch Instance"**
3. Wait for instance to be created (takes 1-2 minutes)
4. Click **"View all instances"**

## Step 3: Get Instance Details

1. In the EC2 Dashboard, you'll see your instance
2. Wait until **"Instance State"** shows **"Running"** (green)
3. Note these important details:
   - **Instance ID**: `i-xxxxxxxxxxxxx`
   - **Public IPv4 address**: `x.x.x.x` (THIS IS YOUR SERVER IP!)
   - **Public IPv4 DNS**: `ec2-x-x-x-x.compute-1.amazonaws.com`

**Save the Public IP address - you'll need it!**

## Step 4: Connect to Your EC2 Instance

### Option A: Using SSH (Mac/Linux)

1. **Change permissions on key file**:
   ```bash
   chmod 400 ~/Downloads/ubermark-key.pem
   # Or wherever you saved it
   ```

2. **Connect to instance**:
   ```bash
   ssh -i ~/Downloads/ubermark-key.pem ec2-user@YOUR_PUBLIC_IP
   ```
   
   For Ubuntu instances, use:
   ```bash
   ssh -i ~/Downloads/ubermark-key.pem ubuntu@YOUR_PUBLIC_IP
   ```

3. **First time connection**: Type `yes` when asked to continue

4. **You're in!** You should see the EC2 prompt:
   ```
   [ec2-user@ip-xxx-xxx-xxx-xxx ~]$
   ```

### Option B: Using AWS Systems Manager Session Manager (No SSH Key Needed)

1. In EC2 Dashboard, select your instance
2. Click **"Connect"** button
3. Choose **"Session Manager"** tab
4. Click **"Connect"**
5. Opens a browser-based terminal

### Option C: Using EC2 Instance Connect (Browser-based)

1. In EC2 Dashboard, select your instance
2. Click **"Connect"** button
3. Choose **"EC2 Instance Connect"** tab
4. Click **"Connect"**
5. Opens a browser-based terminal

## Step 5: Initial Server Setup

Once connected, run these commands:

### For Amazon Linux 2023:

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

# Verify installations
java -version        # Should show Java 17
mysql --version      # Should show MySQL version
nginx -v            # Should show Nginx version
mvn -version        # Should show Maven version
node --version      # Should show v18.x.x
npm --version       # Should show npm version
```

### For Ubuntu 22.04:

```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install Java 17
sudo apt install openjdk-17-jdk -y

# Install MySQL
sudo apt install mysql-server -y

# Install Nginx
sudo apt install nginx -y

# Install Maven
sudo apt install maven -y

# Install Node.js 18
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt install -y nodejs

# Verify installations
java -version
mysql --version
nginx -v
mvn -version
node --version
npm --version
```

## Step 6: Setup MySQL Database

### Option A: MySQL on EC2 (Simple)

```bash
# Start MySQL service
sudo systemctl start mysqld  # Amazon Linux
# sudo systemctl start mysql  # Ubuntu

# Enable MySQL to start on boot
sudo systemctl enable mysqld  # Amazon Linux
# sudo systemctl enable mysql  # Ubuntu

# Secure MySQL installation
sudo mysql_secure_installation

# Follow prompts:
# - Set root password (remember this!)
# - Remove anonymous users: Yes
# - Disallow root login remotely: Yes
# - Remove test database: Yes
# - Reload privilege tables: Yes

# Create database
mysql -u root -p
```

Then in MySQL:
```sql
CREATE DATABASE ubermark;
USE ubermark;

-- Copy and paste the content from database/schema.sql
-- Or we'll do this during deployment

EXIT;
```

### Option B: AWS RDS (Recommended for Production)

1. Go to [RDS Console](https://console.aws.amazon.com/rds/)
2. Click **"Create database"**
3. Configuration:
   - **Engine**: MySQL
   - **Version**: MySQL 8.0
   - **Template**: Free tier (or Production)
   - **DB instance identifier**: `ubermark-db`
   - **Master username**: `admin`
   - **Master password**: (choose strong password)
   - **Instance class**: `db.t3.micro` (free tier)
   - **Storage**: 20 GB
   - **Public access**: Yes (or configure VPC)
4. Click **"Create database"**
5. Wait for creation (takes 5-10 minutes)
6. Note the **Endpoint**: `ubermark-db.xxxxx.us-east-1.rds.amazonaws.com`

## Step 7: Configure Security Groups

### For Database Access (if using RDS):

1. Go to **RDS Console** → Your database → **Connectivity & security**
2. Click on **Security group**
3. **Edit inbound rules**:
   - Add rule:
     - Type: MySQL/Aurora
     - Source: Select your EC2 security group (`ubermark-sg`)
     - Description: Allow EC2 access

### For EC2:

Your security group should already have:
- SSH (port 22) - Your IP
- HTTP (port 80) - 0.0.0.0/0
- HTTPS (port 443) - 0.0.0.0/0

## Step 8: Test Your Setup

```bash
# Test Java
java -version

# Test MySQL connection (if using RDS)
mysql -h your-rds-endpoint -u admin -p

# Test Nginx
sudo systemctl start nginx
sudo systemctl enable nginx
curl http://localhost
# Should show Nginx welcome page

# Test that you can access from browser
# Go to: http://YOUR_PUBLIC_IP
# Should see Nginx welcome page
```

## Step 9: Get Ready for Deployment

You're now ready to deploy! You have:

✅ EC2 instance running  
✅ All required software installed  
✅ Database ready  
✅ Security groups configured  

## Next Steps

1. **Update deployment script** (`aws/deploy-to-ec2.sh`):
   ```bash
   EC2_HOST="YOUR_PUBLIC_IP"
   EC2_USER="ec2-user"  # or "ubuntu"
   KEY_PATH="~/.ssh/ubermark-key.pem"
   ```

2. **Run deployment**:
   ```bash
   ./aws/deploy-to-ec2.sh
   ```

## Common Issues & Solutions

### Can't Connect via SSH?

**Error: "Permission denied (publickey)"**
- Make sure key file permissions: `chmod 400 your-key.pem`
- Check you're using correct username: `ec2-user` (Amazon Linux) or `ubuntu` (Ubuntu)
- Verify you're using correct public IP

**Error: "Connection timed out"**
- Check security group allows SSH from your IP
- Verify instance is running
- Check if you're behind a firewall/VPN

### Can't Access Website?

- Check security group allows HTTP (port 80)
- Verify Nginx is running: `sudo systemctl status nginx`
- Check Nginx logs: `sudo tail -f /var/log/nginx/error.log`

### Database Connection Issues?

- Verify MySQL/RDS is running
- Check security group allows connection
- Verify credentials are correct
- Test connection: `mysql -h endpoint -u user -p`

## Cost Monitoring

**Set up billing alerts:**

1. Go to [Billing Dashboard](https://console.aws.amazon.com/billing/)
2. Click **"Budgets"** → **"Create budget"**
3. Set up alerts for spending thresholds
4. Recommended: Alert at $10, $25, $50

## Free Tier Limits

- **EC2**: 750 hours/month of t2.micro or t3.micro
- **RDS**: 750 hours/month of db.t2.micro or db.t3.micro
- **Storage**: 30 GB
- **Data Transfer**: 100 GB/month

**Most development/testing stays within free tier!**

## Security Best Practices

1. ✅ Use SSH keys (not passwords)
2. ✅ Restrict SSH to your IP only
3. ✅ Use security groups (firewall)
4. ✅ Keep software updated
5. ✅ Use strong database passwords
6. ✅ Enable HTTPS (SSL certificates)
7. ✅ Set up CloudWatch monitoring
8. ✅ Regular backups

## Quick Reference

| What | Value |
|------|-------|
| EC2 Public IP | `x.x.x.x` |
| SSH Command | `ssh -i key.pem ec2-user@IP` |
| Database Endpoint | `your-db.xxxxx.rds.amazonaws.com` |
| Security Group | `ubermark-sg` |
| Instance Type | `t3.micro` (free tier) |

## Need Help?

- **AWS Documentation**: https://docs.aws.amazon.com/ec2/
- **AWS Support**: https://console.aws.amazon.com/support/
- **EC2 User Guide**: https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/

## Ready to Deploy?

Once your EC2 is set up, follow the deployment guide:
```bash
# Read the deployment guide
cat aws/EC2_DEPLOYMENT_GUIDE.md

# Or use the quick deploy script
./aws/quick-deploy.sh
```

