# Wireframe

Drupal site with wireframe theme for rapid prototyping.

## Requirements

- Docker (or Colima for macOS)

## Installation/Setup

### Quick Setup (Recommended)

1. Clone the repo
2. Ensure `database.sql` and `files.zip` are in the project root directory
3. From the root of the site's directory, run:
   ```bash
   docker compose build
   docker compose up -d
   ```
4. Launch Docker CLI `docker exec -it wireframe bash` or in Docker Desktop (Open in Terminal)
5. Run the automated setup script: `./setup.sh`
   - This will install Composer dependencies, configure Drupal, import the database, extract files, and build the theme
6. Open your site in the browser at **http://localhost:8000**
7. Log in with `admin` / `admin` (change this password!)
8. Create a new branch to begin development

### Theme Development

The Docker container includes Node.js v20 and npm. To watch for theme changes:

1. Enter the Docker container: `docker exec -it wireframe bash`
2. Navigate to the theme: `cd web/themes/custom/wireframe`
3. Run the watch command: `npm run watch`

This will automatically rebuild the CSS when you make changes to the theme files.

### Manual Setup

If you prefer to set up manually or need to troubleshoot:

1. Clone the repo
2. From the root of the site's directory, run `docker compose up` or `docker-compose up`, depending on your docker tools
3. Launch Docker CLI `docker exec -it wireframe bash` or in Docker Desktop (Open in Terminal)
4. Run `composer install` from within the Docker CLI
5. Copy /web/sites/example.settings.local.php to /web/sites/default/settings.local.php (note the directory change)
6. Copy /web/sites/default/default.settings.php to /web/sites/default/settings.php
7. Uncomment these lines near the end of settings.php:
   ```php
   if (file_exists($app_root . '/' . $site_path . '/settings.local.php')) {
     include $app_root . '/' . $site_path . '/settings.local.php';
   }
   ```
8. Generate a new unique hash salt using Drush within the Docker CLI, make sure you are in the "web" directory:
   ```bash
   drush php-eval 'echo \Drupal\Component\Utility\Crypt::randomBytesBase64(55) . "\n";'
   ```
9. Update the hash salt in settings.local.php with the value from the previous step:
   ```php
   $settings['hash_salt'] = 'paste-hash-from-previous-step-here';
   ```
10. Add the database configuration to the bottom of `settings.local.php`:
    ```php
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
    $settings['config_sync_directory'] = '../config/sync';
    ```
11. Import the database:
    ```bash
    drush -r web sql:cli < database.sql
    ```
12. Extract files (if you have files.zip):
    ```bash
    unzip -o files.zip -d web/sites/default/
    chmod -R 755 web/sites/default/files
    ```
13. Clear cache and run database updates:
    ```bash
    drush -r web cache:rebuild
    drush -r web updatedb --yes
    ```
14. Install theme dependencies and build:
    ```bash
    cd web/themes/custom/wireframe
    npm install
    npm run build
    cd /var/www/html
    ```
15. Open your site in the browser to make sure everything is working correctly
16. Create a new branch to begin development

## Notes

Everything in Drupal core is ignored, including the scaffold files.

All configuration changes should be done locally in `settings.local.php` and `services.local.yml` and not commited to the repo. Sync the config after pushing to remote environments. You can override configuration per environment in `settings.local.php`.
```
$config['system.site']['page']['front'] = '/node/1';
```

This Drupal site utilizes Single Directory Components (SDC). This should be utilized whenever possible to limit code duplication.

Paragraphs should be named with reusability in mind. For example, a paragraph that is built to display a grid of product benefits should not be called "Product Benefits" but something more generic like "Content Grid" so it can be used to display other content.