#!/usr/bin/env bash
set -euo pipefail

echo "Updating system..."
sudo yum update -y

echo "Installing Nginx..."
sudo amazon-linux-extras enable nginx1
sudo yum clean metadata
sudo yum install -y nginx

echo "Configuring web root..."
sudo mkdir -p /usr/share/nginx/html
sudo cp -r /home/ec2-user/app/* /usr/share/nginx/html/ || true
sudo chown -R nginx:nginx /usr/share/nginx/html
sudo chmod -R 755 /usr/share/nginx/html

echo "Enabling Nginx on startup..."
sudo systemctl enable nginx
sudo systemctl start nginx

echo "Setup complete. Nginx status:"
sudo systemctl status nginx --no-pager
