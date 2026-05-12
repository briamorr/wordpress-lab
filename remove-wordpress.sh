#!/bin/bash

DB_NAME="wordpress"
DB_USER="wp_user"

if [ "$EUID" -ne 0 ]; then 
  echo "Please run as root (use sudo)"
  exit
fi

echo "Starting WordPress removal..."

# 1. Remove Database and User using auth_socket
echo "Dropping database and user via system root..."
mysql -e "DROP DATABASE IF EXISTS ${DB_NAME};"
mysql -e "DROP USER IF EXISTS '${DB_USER}'@'localhost';"
mysql -e "FLUSH PRIVILEGES;"

# 2. Wipe the Web Directory
echo "Cleaning /var/www/html/..."
# This deletes hidden files (like .htaccess) and standard files
find /var/www/html/ -mindepth 1 -delete

# 3. Create a placeholder index
echo "WordPress Removed" > /var/www/html/index.html

# 4. Cleanup Temp
rm -rf /tmp/wordpress /tmp/latest.tar.gz

echo "Done. WordPress files and database records have been purged."
