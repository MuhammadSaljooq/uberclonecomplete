# AWS Deployment Guide

This directory contains deployment configurations and scripts for AWS services.

## EC2 Deployment

### Prerequisites
- AWS EC2 instance running (Amazon Linux 2 or Ubuntu)
- MySQL database accessible from EC2 (RDS or EC2 instance)
- Java 17+ installed on EC2
- Maven installed (for building) or transfer pre-built JAR

### Steps

1. **Configure EC2 Instance**
   - Install Java 17: `sudo yum install java-17-amazon-corretto` (Amazon Linux)
   - Install MySQL client if needed
   - Open port 8080 in security group

2. **Update Configuration**
   - Edit `ec2-deploy.sh` with your EC2 details
   - Update database connection in `application.properties` for production

3. **Deploy**
   ```bash
   chmod +x aws/ec2-deploy.sh
   ./aws/ec2-deploy.sh
   ```

4. **Manual Deployment**
   ```bash
   # Build
   cd backend
   mvn clean package -DskipTests
   
   # Copy to EC2
   scp -i ~/.ssh/your-key.pem target/ubermark-backend-1.0.0.jar ec2-user@your-instance:/home/ec2-user/
   
   # SSH and run
   ssh -i ~/.ssh/your-key.pem ec2-user@your-instance
   java -jar -Dspring.profiles.active=production ubermark-backend-1.0.0.jar
   ```

## Lambda Deployment

See `lambda/README.md` for Lambda-specific deployment instructions.

## RDS MySQL Setup

1. **Create RDS Instance**
   - Engine: MySQL 8.0
   - Instance class: db.t3.micro (for development)
   - Storage: 20GB
   - Master username/password

2. **Update Security Group**
   - Allow inbound from EC2 security group on port 3306

3. **Update application.properties**
   ```properties
   spring.datasource.url=jdbc:mysql://your-rds-endpoint:3306/ubermark
   spring.datasource.username=your_username
   spring.datasource.password=your_password
   ```

## Production Considerations

- Use environment variables or AWS Secrets Manager for sensitive data
- Set up CloudWatch for logging
- Configure auto-scaling for EC2
- Use Application Load Balancer for high availability
- Enable HTTPS with SSL certificates
- Set up CloudFront for frontend CDN
- Implement proper backup strategy for RDS

