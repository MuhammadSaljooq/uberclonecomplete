# EC2 Instance Status

**EC2 IP:** 54.87.135.51  
**Status:** ✅ Connected and Setup Complete

## Software Installed

✅ **Java 17** - Amazon Corretto  
✅ **Node.js 18.20.8** - Installed  
✅ **Nginx 1.28.0** - Installed  
✅ **Maven 3.8.4** - Installed  
✅ **MySQL 8.0** - Installed and Running  

## Database Configuration

- **Database Name:** `ubermark`
- **Root Password:** `UberMark2024!MySQL`
- **Connection:** `localhost:3306`
- **Status:** ✅ Database created, schema loaded

## Next Steps

1. **Update Backend Configuration**
   - Edit `backend/src/main/resources/application-production.properties`
   - Update database password: `UberMark2024!MySQL`
   - Update CORS to allow your EC2 IP

2. **Deploy Application**
   ```bash
   ./aws/deploy-to-ec2.sh
   ```

3. **Access Your Application**
   - Frontend: http://54.87.135.51
   - Backend API: http://54.87.135.51/api

## Connection Commands

```bash
# SSH into EC2
ssh -i ubermark.pem ec2-user@54.87.135.51

# Connect to MySQL
mysql -u root -p'UberMark2024!MySQL'

# Check services
sudo systemctl status mysqld
sudo systemctl status nginx
```

## Important Notes

- MySQL root password: `UberMark2024!MySQL`
- For production, consider using AWS RDS instead
- Update application.properties with the correct database password
- Ensure security groups allow HTTP (80) and HTTPS (443)

