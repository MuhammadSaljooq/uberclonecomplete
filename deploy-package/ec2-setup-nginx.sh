#!/bin/bash

# Nginx Setup Script for EC2
# Run this script on the EC2 instance with sudo

set -e

NGINX_CONFIG="/etc/nginx/conf.d/ubermark.conf"
DOMAIN_OR_IP="${1:-localhost}"  # Use first argument or default to localhost

echo "Setting up Nginx for UberMark..."

# Create Nginx configuration
cat > $NGINX_CONFIG << EOF
server {
    listen 80;
    server_name $DOMAIN_OR_IP;

    root /var/www/ubermark;
    index index.html;

    # Gzip compression
    gzip on;
    gzip_vary on;
    gzip_min_length 1024;
    gzip_types text/plain text/css text/xml text/javascript application/x-javascript application/xml+rss application/json;

    # Serve React app
    location / {
        try_files \$uri \$uri/ /index.html;
    }

    # Proxy API requests to backend
    location /api {
        proxy_pass http://localhost:8080;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_cache_bypass \$http_upgrade;
        
        # Timeouts
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }

    # Security headers
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;

    # Cache static assets
    location ~* \.(jpg|jpeg|png|gif|ico|css|js|svg|woff|woff2|ttf|eot)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
}
EOF

# Test Nginx configuration
nginx -t

if [ $? -eq 0 ]; then
    # Enable and start Nginx
    systemctl enable nginx
    systemctl restart nginx
    echo "✓ Nginx configured and started"
else
    echo "Error: Nginx configuration test failed!"
    exit 1
fi

echo "✓ Nginx setup complete"
echo ""
echo "Access your application at: http://$DOMAIN_OR_IP"


