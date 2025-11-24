# Data Model: PHP 8.3.28 Extension Manager

**Feature**: 001-php-extension-manager
**Date**: 2025-11-24

## Entities

### Extension

Represents a PHP extension that can be enabled or disabled.

**Attributes**:
- `name` (string, required): Unique identifier (e.g., "redis", "imagick")
- `display_name` (string, required): Human-readable name (e.g., "Redis", "ImageMagick")
- `description` (string, required): Brief explanation of functionality
- `category` (enum, required): One of: Database, Caching, Graphics, Security, Networking, Text, System, Development
- `version` (string, required): Extension version (e.g., "6.0.2")
- `type` (enum, required): "core" | "bundled" | "pecl"
- `enabled` (boolean, required): Current activation status
- `priority` (enum, required): "essential" | "recommended" | "optional"
- `file_path` (string, required): Absolute path to .so file
- `dependencies` (array<string>, optional): List of required extension names
- `system_libraries` (array<string>, optional): Required shared libraries (e.g., ["libpng.so.16"])

**Validation Rules**:
- `name`: Must match regex `^[a-z0-9_]+$`, max length 50
- `enabled`: Can only be true if all dependencies are met
- `file_path`: Must exist and be readable

**State Transitions**:
```
disabled → enabled (if dependencies met)
enabled → disabled (anytime)
```

---

### PhpConfig

Represents the global PHP 8.3.28 configuration state.

**Attributes**:
- `version` (string, required): PHP version (e.g., "8.3.28")
- `config_file_path` (string, required): Path to php.ini
- `conf_d_path` (string, required): Path to conf.d directory
- `extension_dir` (string, required): Path to extensions directory
- `service_status` (enum, required): "running" | "stopped" | "restarting"
- `service_pid` (integer, optional): PHP-FPM process ID (null if stopped)
- `enabled_extensions` (array<string>, required): List of currently enabled extension names
- `memory_limit` (string, required): PHP memory_limit directive
- `upload_max_filesize` (string, required): upload_max_filesize directive
- `post_max_size` (string, required): post_max_size directive
- `max_execution_time` (integer, required): max_execution_time in seconds
- `error_log_path` (string, required): Path to PHP error log
- `last_modified` (datetime, required): Last configuration change timestamp
- `last_restart` (datetime, optional): Last service restart timestamp

**Validation Rules**:
- `memory_limit`, `upload_max_filesize`, `post_max_size`: Must match regex `^\d+(M|G)$`
- `max_execution_time`: Must be between 30 and 3600 seconds
- `service_pid`: Must be valid running process if service_status is "running"

**Relationships**:
- Has many `Extension` (via enabled_extensions list)

---

### ModificationLog

Audit trail of all extension and configuration changes.

**Attributes**:
- `id` (integer, auto-increment, required): Unique log entry ID
- `timestamp` (datetime, required): When action occurred
- `user` (string, required): DSM username who performed action
- `action` (enum, required): "extension_enabled" | "extension_disabled" | "config_updated" | "service_restarted" | "service_failed"
- `target` (string, optional): Extension name or config key affected
- `old_value` (string, optional): Previous value (for updates)
- `new_value` (string, optional): New value (for updates)
- `success` (boolean, required): Whether action succeeded
- `error_message` (string, optional): Error details if success=false
- `ip_address` (string, required): Client IP address

**Validation Rules**:
- `timestamp`: Must not be in the future
- `user`: Must be valid DSM user
- `error_message`: Required if success=false

**Relationships**:
- References `Extension` (if action relates to extension)

---

### VirtualHost (Read-only, from Web Station)

Represents a Web Station virtual host configured to use PHP 8.3.

**Attributes** (informational only, not modifiable):
- `hostname` (string): Virtual host domain/subdomain
- `document_root` (string): Web root directory
- `php_version` (string): Should be "PHP 8.3"
- `enabled` (boolean): Whether virtual host is active

**Note**: This entity is read-only from Web Station API, used only for displaying which sites use PHP 8.3.

---

## Storage Format

### extensions.json
```json
{
  "version": "1.0",
  "last_updated": "2025-11-24T10:30:00Z",
  "extensions": [
    {
      "name": "redis",
      "display_name": "Redis",
      "description": "In-memory data structure store",
      "category": "Caching",
      "version": "6.0.2",
      "type": "pecl",
      "enabled": true,
      "priority": "recommended",
      "file_path": "/var/packages/PHP8328/target/lib/php/extensions/redis.so",
      "dependencies": ["igbinary", "msgpack"],
      "system_libraries": ["liblz4.so"]
    }
  ]
}
```

### config.json
```json
{
  "php_version": "8.3.28",
  "config_file_path": "/var/packages/PHP8328/target/etc/php.ini",
  "conf_d_path": "/var/packages/PHP8328/target/etc/conf.d",
  "extension_dir": "/var/packages/PHP8328/target/lib/php/extensions",
  "service_status": "running",
  "service_pid": 12345,
  "enabled_extensions": ["redis", "memcached", "imagick"],
  "settings": {
    "memory_limit": "256M",
    "upload_max_filesize": "64M",
    "post_max_size": "64M",
    "max_execution_time": 300
  },
  "last_modified": "2025-11-24T10:30:00Z",
  "last_restart": "2025-11-24T10:30:05Z"
}
```

### modifications.log (JSON Lines format)
```jsonl
{"id":1,"timestamp":"2025-11-24T10:30:00Z","user":"admin","action":"extension_enabled","target":"redis","success":true,"ip_address":"192.168.1.100"}
{"id":2,"timestamp":"2025-11-24T10:30:05Z","user":"admin","action":"service_restarted","success":true,"ip_address":"192.168.1.100"}
{"id":3,"timestamp":"2025-11-24T10:35:00Z","user":"admin","action":"extension_disabled","target":"xdebug","success":true,"ip_address":"192.168.1.100"}
```

## Entity Relationships

```
PhpConfig (1) ──< (many) Extension
    │
    └─ enabled_extensions: ["redis", "memcached"]

Extension
    │
    ├─ dependencies: [Extension, Extension, ...]
    └─ enabled: boolean

ModificationLog ─references─> Extension (optional)
ModificationLog ─references─> PhpConfig (optional)

VirtualHost ─uses─> PhpConfig (read-only relationship)
```

## Business Rules

1. **Extension Enabling**:
   - All dependencies must be enabled first
   - All system libraries must be present
   - Service must restart successfully

2. **Extension Disabling**:
   - Check for dependent extensions first (warn user)
   - Service must restart successfully

3. **Configuration Updates**:
   - Backup current config before changes
   - Validate all values before writing
   - Rollback on service restart failure

4. **Audit Logging**:
   - Log all user actions
   - Log all service state changes
   - Retain logs for 90 days

5. **Service Restart**:
   - Maximum restart time: 30 seconds
   - Health check required after restart
   - Automatic rollback if health check fails
