# PHP Extension Configuration Directory

This directory contains individual `.ini` files for each PHP extension.

## Purpose

PHP scans this directory on startup and loads all `.ini` files found here. This allows extensions to be enabled/disabled independently by adding or removing files.

## File Naming Convention

Extension configuration files follow this naming pattern:
```
20-{extension-name}.ini
```

The prefix `20-` ensures extensions are loaded after core PHP initialization (typically `10-` files).

## Example Extension File

**File**: `20-redis.ini`
```ini
; Enable Redis extension
extension=redis
```

## How Extensions Are Managed

### Enable an Extension
Create a new `.ini` file:
```bash
echo "extension=redis" > /var/packages/PHP8328/target/etc/conf.d/20-redis.ini
```

### Disable an Extension
Remove the `.ini` file:
```bash
rm /var/packages/PHP8328/target/etc/conf.d/20-redis.ini
```

### Restart PHP-FPM
After changing extensions:
```bash
/var/packages/PHP8328/scripts/start-stop-status restart
```

## Core Extensions

The following extensions are built into PHP and don't require `.ini` files:
- Core
- date
- pcre
- Reflection
- SPL
- standard

## Available Extensions

See `/var/packages/PHP8328/var/data/extensions.json` for a complete list of available extensions and their status.

## Troubleshooting

### Extension Not Loading
1. Check the `.so` file exists:
   ```bash
   ls -la /var/packages/PHP8328/target/lib/php/extensions/redis.so
   ```

2. Verify dependencies:
   ```bash
   ldd /var/packages/PHP8328/target/lib/php/extensions/redis.so
   ```

3. Check PHP error log:
   ```bash
   tail -f /var/packages/PHP8328/var/logs/php_errors.log
   ```

4. List loaded extensions:
   ```bash
   /var/packages/PHP8328/target/bin/php -m
   ```

## Extension Manager UI

For a graphical interface to manage extensions:
1. Open DSM Package Center
2. Locate "PHP 8.3.28" package
3. Click "Open" button
4. Use the web interface to enable/disable extensions

The UI automatically manages files in this directory.
