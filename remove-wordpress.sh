#!/bin/bash

# Define variables used during install
DB_NAME="wordpress"
DB_USER="wp_user"

echo "Starting passwordless WordPress removal..."

# 1. Remove Database and User using socket authentication
# This works because the script is run with sudo
echo "Dropping database and user..."
mysql -e "DROP DATABASE IF EXISTS ${DB_NAME};"
mysql -e "DROP USER IF EXISTS '${DB_USER}'@'localhost';"
mysql -e "FLUSH PRIVILEGES;"

# 2. Wipe the Web Root
echo "Deleting files from /var/www/html/..."
# -v makes it verbose so you see what is being deleted
rm -rfv /var/www/html/*
rm -rfv /var/www/html/.* 2>/dev/null

# 3. Restore default index
echo "DoneIf you want to remove WordPress without needing to provide a password as an argument—either because you have a `.my.cnf` file configured for passwordless root access or because your MySQL installation allows `auth_socket` (common in Ubuntu default installs)—you can use this version.

This script uses `sudo mysql` which, on Ubuntu, typically allows the system root user to log into the database root user without a password prompt.

### 🗑️ Passwordless Removal Script
```bash
#!/bin/bash

DB_NAME="wordpress"
DB_USER="wp_user"

# Ensure```

---

### 🛠️ How to use it:
1.  Save it: `nano remove_wp.sh`
2.  Make it executable: `chmod +x remove_wp.sh`
3.  Run it (no password needed):
    ```bash
    sudo ./remove_wp.sh
    ```

### ⚠️ Why this works:
* script is run as root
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
