#!/bin/bash

# Check if password argument is provided
if [ -z "$1" ]; then
    echo "Usage: $0 <db_password>"
    exit 1
fi

DB_PASS=$1
DB_NAME="wordpress"
DB_USER="wp_user"

# Update system
echo "Updating system packages..."
apt update && apt upgrade -y

# Install LAMP Stack & PHP extensions
echo "Installing Apache, MySQL, and PHP..."
apt install -y apache2 mysql-server php libapache2-mod-php php-mysql php-curl php-gd php-mbstring php-xml php-xmlrpc php-soap php-intl php-zip

# Secure MySQL and create Database
echo "Configuring Database..."
mysql -e "CREATE DATABASE IF NOT EXISTS ${DB_NAME} DEFAULT CHARACTER SET utf8 COLLATE utf8_unicode_ci;"
mysql -e "CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASS}';"
mysql -e "GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'localhost';"
mysql -e "FLUSH PRIVILEGES;"

# Download and extract WordPress
echo "Downloading WordPress..."
cd /tmp
curl -O https://wordpress.org/latest.tar.gz
tar xzvf latest.tar.gz
touch /tmp/wordpress/.htaccess
cp /tmp/wordpress/wp-config-sample.php /tmp/wordpress/wp-config.php

# Configure wp-config.php
echo "Setting up wp-config.php..."
sed -i "s/database_name_here/$DB_NAME/" /tmp/wordpress/wp-config.php
sed -i "s/username_here/$DB_USER/" /tmp/wordpress/wp-config.php
sed -i "s/password_here/$DB_PASS/" /tmp/wordpress/wp-config.php

# Move files to web root
echo "Deploying files to /var/www/html/..."
cp -a /tmp/wordpress/. /var/www/html/
rm /var/www/html/index.html

# Set permissions
echo "Setting permissions..."
chown -R www-data:www-data /var/www/html
find /var/www/html/ -type d -exec chmod 750 {} \;
find /var/www/html/ -type f -exec chmod 640 {} \;

# Enable Apache Rewrite Module
a2enmod rewrite
systemctl restart apache2

echo "----------------------------------------------------"
echo "WordPress installation complete!"
echo "Navigate to http://$(hostname -I | awk '{print $1}') to finish setup."
echo "----------------------------------------------------"
