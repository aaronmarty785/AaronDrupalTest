#!/bin/bash

# Wireframe Drupal Setup Script
# This script automates the initial setup process for the Drupal site
# Run this script from within the Docker container after running docker compose up

set -e  # Exit on any error

echo "=========================================="
echo "Wireframe Drupal Setup Script"
echo "=========================================="
echo ""

# Color codes for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Step 1: Install Composer dependencies
echo -e "${YELLOW}Step 1: Installing Composer dependencies...${NC}"
if [ ! -d "vendor" ]; then
    composer install
    echo -e "${GREEN}✓ Composer dependencies installed${NC}"
else
    echo -e "${GREEN}✓ Composer dependencies already installed${NC}"
fi
echo ""

# Step 2: Copy settings.local.php
echo -e "${YELLOW}Step 2: Setting up settings.local.php...${NC}"
if [ ! -f "web/sites/default/settings.local.php" ]; then
    cp web/sites/example.settings.local.php web/sites/default/settings.local.php
    echo -e "${GREEN}✓ settings.local.php created${NC}"
else
    echo -e "${GREEN}✓ settings.local.php already exists${NC}"
fi
echo ""

# Step 3: Generate hash salt
echo -e "${YELLOW}Step 3: Generating hash salt...${NC}"
HASH_SALT=$(./vendor/bin/drush -r web php-eval 'echo \Drupal\Component\Utility\Crypt::randomBytesBase64(55);')
echo -e "${GREEN}✓ Hash salt generated${NC}"
echo ""

# Step 4: Add hash salt to settings.local.php
echo -e "${YELLOW}Step 4: Adding hash salt to settings.local.php...${NC}"
if ! grep -q "hash_salt" web/sites/default/settings.local.php; then
    cat >> web/sites/default/settings.local.php << EOF

/**
 * Salt for one-time login links, cancel links, form tokens, etc.
 */
\$settings['hash_salt'] = '$HASH_SALT';
EOF
    echo -e "${GREEN}✓ Hash salt added to settings.local.php${NC}"
else
    echo -e "${GREEN}✓ Hash salt already configured${NC}"
fi
echo ""

# Step 5: Add database configuration
echo -e "${YELLOW}Step 5: Adding database configuration...${NC}"
if ! grep -q "wireframe_db" web/sites/default/settings.local.php; then
    cat >> web/sites/default/settings.local.php << 'EOF'

/**
 * Database configuration.
 */
$databases['default']['default'] = array (
  'database' => 'wireframe',
  'username' => 'wireframe',
  'password' => 'm3c@Z4p#As7w!P',
  'prefix' => '',
  'host' => 'wireframe_db',
  'port' => '3306',
  'namespace' => 'Drupal\\Core\\Database\\Driver\\mysql',
  'driver' => 'mysql',
);

/**
 * Config sync directory.
 */
$settings['config_sync_directory'] = '../config/sync';
EOF
    echo -e "${GREEN}✓ Database configuration added${NC}"
else
    echo -e "${GREEN}✓ Database configuration already exists${NC}"
fi
echo ""

# Step 6: Copy and modify settings.php
echo -e "${YELLOW}Step 6: Setting up settings.php...${NC}"
if [ ! -f "web/sites/default/settings.php" ]; then
    cp web/sites/default/default.settings.php web/sites/default/settings.php
    echo -e "${GREEN}✓ settings.php created${NC}"
else
    echo -e "${GREEN}✓ settings.php already exists${NC}"
fi

# Uncomment the settings.local.php include in settings.php
if ! grep -q "^if (file_exists(\$app_root . '/' . \$site_path . '/settings.local.php'))" web/sites/default/settings.php; then
    # Remove the commented version and add uncommented version
    sed -i '/^# if (file_exists($app_root/,/^# }/d' web/sites/default/settings.php
    cat >> web/sites/default/settings.php << 'EOF'

if (file_exists($app_root . '/' . $site_path . '/settings.local.php')) {
  include $app_root . '/' . $site_path . '/settings.local.php';
}
EOF
    echo -e "${GREEN}✓ settings.local.php include enabled in settings.php${NC}"
else
    echo -e "${GREEN}✓ settings.local.php include already enabled${NC}"
fi
echo ""

# Step 7: Set proper permissions
echo -e "${YELLOW}Step 7: Setting file permissions...${NC}"
chmod 644 web/sites/default/settings.php
chmod 644 web/sites/default/settings.local.php
echo -e "${GREEN}✓ File permissions set${NC}"
echo ""

# Step 8: Install Drupal
echo -e "${YELLOW}Step 8: Installing Drupal...${NC}"
echo "This may take a few minutes..."
echo ""

# Check if Drupal is already installed
if ./vendor/bin/drush -r web status bootstrap 2>/dev/null | grep -q "Successful"; then
    echo -e "${GREEN}✓ Drupal is already installed${NC}"
else
    echo "Installing Drupal with standard profile..."
    # URL encode the password: # = %23, ! = %21, @ = %40
    ./vendor/bin/drush -r web site:install standard \
        --db-url='mysql://wireframe:m3c%40Z4p%23As7w%21P@wireframe_db:3306/wireframe' \
        --site-name="Wireframe" \
        --account-name=admin \
        --account-pass=admin \
        --yes

    echo -e "${GREEN}✓ Drupal installed successfully${NC}"
    echo ""
    echo -e "${YELLOW}Login credentials:${NC}"
    echo "  Username: admin"
    echo "  Password: admin"
    echo "  ${RED}IMPORTANT: Change this password immediately!${NC}"
fi
echo ""

echo "=========================================="
echo -e "${GREEN}Setup Complete!${NC}"
echo "=========================================="
echo ""
echo "Next steps:"
echo "1. Compile the theme by running (from your host machine):"
echo "   nvm use 20 && cd web/themes/custom/wireframe && npm install && npm run watch"
echo ""
echo "2. Open your site in the browser at http://localhost:8000"
echo ""
echo "3. Log in with username 'admin' and password 'admin' (change this!)"
echo ""
echo "4. Create a new branch to begin development"
echo ""

