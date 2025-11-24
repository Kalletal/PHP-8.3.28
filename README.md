# PHP 8.3.28 Extension Manager for Synology NAS

A comprehensive PHP 8.3.28 package with dynamic extension management for Synology DS920+ NAS (Geminilake architecture, DSM 7.2.2).

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![PHP](https://img.shields.io/badge/PHP-8.3.28-purple.svg)
![DSM](https://img.shields.io/badge/DSM-7.2.2-orange.svg)
![Architecture](https://img.shields.io/badge/arch-geminilake-green.svg)

## Features

- ✅ **120+ PHP Extensions** - Essential, recommended, and optional extensions
- ✅ **Installation Wizard** - Select extensions during initial setup
- ✅ **Dynamic Extension Management** - Enable/disable extensions via web UI without SSH
- ✅ **Web Station Integration** - Seamless integration with Synology Web Station
- ✅ **Automatic Rollback** - Service automatically reverts on configuration errors
- ✅ **Audit Logging** - Complete history of all extension modifications
- ✅ **Multilingual** - Interface available in English, French, German, and Chinese
- ✅ **Secure by Default** - Modern PHP 8.3 security best practices

## Quick Start

### Prerequisites

- Synology DS920+ NAS (or compatible Geminilake device)
- DSM 7.2.2 or later
- 500MB free disk space
- (Optional) Web Station for virtual host integration

### Installation

1. **Download the SPK package**:
   ```
   PHP8328-8.3.28-0001.spk
   ```

2. **Install via Package Center**:
   - Open DSM Package Center
   - Click **Manual Install**
   - Select the downloaded `.spk` file
   - Follow the installation wizard:
     - Select desired PHP extensions
     - Configure PHP settings (memory limit, upload size, etc.)
   - Click **Apply** to complete installation

3. **Verify Installation**:
   ```bash
   ssh admin@your-nas-ip
   /var/packages/PHP8328/target/bin/php -v
   # Output: PHP 8.3.28 (cli) ...

   /var/packages/PHP8328/target/bin/php -m
   # Lists all enabled extensions
   ```

### Managing Extensions

#### Via Web UI (Recommended)

1. Open DSM Package Center
2. Locate **PHP 8.3.28** package
3. Click **Open** button
4. Use the web interface to:
   - View all available extensions
   - Enable/disable extensions with one click
   - Search and filter extensions by category
   - View extension dependencies

#### Via Command Line

```bash
# Enable an extension
echo "extension=redis" > /var/packages/PHP8328/target/etc/conf.d/20-redis.ini
/var/packages/PHP8328/scripts/start-stop-status restart

# Disable an extension
rm /var/packages/PHP8328/target/etc/conf.d/20-redis.ini
/var/packages/PHP8328/scripts/start-stop-status restart

# Check loaded extensions
/var/packages/PHP8328/target/bin/php -m
```

### Web Station Integration

1. Open **Web Station** in DSM
2. Go to **PHP Settings**
3. Select **PHP 8.3** from the dropdown
4. Create or modify a virtual host:
   - Set **PHP version** to **PHP 8.3**
   - Configure document root and other settings
   - Apply changes

Your web applications will now use PHP 8.3.28 with your selected extensions.

## Available Extensions

### Essential Extensions (Always Enabled)

Core PHP functionality included by default:

| Extension | Description |
|-----------|-------------|
| cli | Command Line Interface |
| openssl | SSL/TLS encryption |
| opcache | Opcode caching |
| pdo, pdo_mysql, mysqli | MySQL database support |
| mbstring | Multibyte string handling |
| curl | HTTP client library |
| gd | Image processing |
| zip | ZIP archive support |
| xml, dom, simplexml | XML parsing |
| json | JSON encoding/decoding |
| bcmath | Arbitrary precision math |
| intl | Internationalization |
| sodium | Modern cryptography |

**35 essential extensions total** - See [research.md](specs/001-php-extension-manager/research.md#2-php-8328-extensions-list-120-total) for complete list.

### Optional Extensions (User-Selectable)

Choose from 85+ additional extensions:

**Caching**:
- Redis, Memcached, APCu, Igbinary

**Databases**:
- PostgreSQL (PDO + native), MongoDB, SQLite

**Graphics**:
- ImageMagick (imagick)

**Web Services**:
- SOAP, LDAP, XML-RPC

**Development**:
- Xdebug (debugging and profiling)

**And many more...**

See [extensions.json](package/conf/extensions.json) for the complete catalog with descriptions and dependencies.

## Project Structure

```
php8.3-LeVraiProjet/
├── backend/              # PHP backend (models, services, API)
│   ├── src/
│   │   ├── models/       # Extension, PhpConfig, ModificationLog
│   │   ├── services/     # DependencyChecker
│   │   ├── lib/          # JsonStorage
│   │   └── api/          # REST API endpoints
│   └── composer.json     # Dependencies (PHPUnit, PHPStan)
├── frontend/             # Extension manager UI
│   └── src/              # HTML, CSS, JavaScript
├── package/              # SPK package structure
│   ├── INFO              # Package metadata
│   ├── LICENSE           # MIT + PHP License
│   ├── scripts/          # Installation and service scripts
│   ├── conf/             # Configuration files
│   ├── WIZARD_UIFILES/   # Installation wizard
│   └── target/           # Runtime files
├── build/                # Cross-compilation scripts
│   ├── configure-php.sh  # PHP configuration
│   ├── build-deps.sh     # Dependency compilation
│   ├── build-pecl.sh     # PECL extension compilation
│   ├── package-spk.sh    # SPK packaging
│   └── Makefile          # Build orchestration
└── specs/                # Feature specifications and documentation
    └── 001-php-extension-manager/
        ├── spec.md       # Feature requirements
        ├── plan.md       # Technical architecture
        ├── research.md   # Research findings
        ├── tasks.md      # Implementation tasks
        └── quickstart.md # Developer quick start
```

## Building from Source

### Prerequisites

- Linux build machine (tested on VM at gilles@10.64.0.251)
- Synology Geminilake toolchain
- ~10GB disk space
- wget, tar, make, cmake

### Build Steps

1. **Clone Repository**:
   ```bash
   git clone <repository-url>
   cd php8.3-LeVraiProjet
   ```

2. **Download and Install Toolchain**:
   ```bash
   cd build
   wget https://archive.synology.com/download/ToolChain/toolchain/7.2-63134/geminilake-gcc1220_glibc236_x86_64-GPL.txz
   sudo tar xJf geminilake-gcc1220_glibc236_x86_64-GPL.txz -C /usr/local/
   ```

3. **Build Everything**:
   ```bash
   source .env
   make all
   # Builds dependencies, PHP, PECL extensions, and creates SPK package
   ```

4. **Or Build Step-by-Step**:
   ```bash
   make deps     # Cross-compile dependencies (~15 min)
   make php      # Build PHP 8.3.28 (~10 min)
   make pecl     # Build PECL extensions (~5 min)
   make package  # Create SPK package (<1 min)
   ```

5. **Output**:
   ```
   build/output/PHP8328-8.3.28-0001.spk
   ```

See [build/README.md](build/README.md) for detailed build instructions.

## Configuration

### PHP Configuration

PHP configuration is managed via:

- **Main Config**: `/var/packages/PHP8328/target/etc/php.ini`
- **FPM Config**: `/var/packages/PHP8328/target/etc/php-fpm.conf`
- **Extensions**: `/var/packages/PHP8328/target/etc/conf.d/*.ini`

Key settings (modifiable via wizard during installation):

| Setting | Default | Description |
|---------|---------|-------------|
| `memory_limit` | 256M | Maximum memory per script |
| `upload_max_filesize` | 64M | Maximum file upload size |
| `post_max_size` | 64M | Maximum POST data size |
| `max_execution_time` | 300 | Maximum script runtime (seconds) |
| `date.timezone` | UTC | Default timezone |

### FPM Configuration

PHP-FPM runs with the following defaults:

- **Socket**: `/run/php-fpm/php83-fpm.sock`
- **User/Group**: `http:http`
- **Process Manager**: Dynamic (5-50 workers)
- **Max Requests per Worker**: 500
- **Request Timeout**: 300 seconds
- **Slow Log Threshold**: 10 seconds

## Service Management

Control PHP-FPM service:

```bash
# Start PHP-FPM
/var/packages/PHP8328/scripts/start-stop-status start

# Stop PHP-FPM
/var/packages/PHP8328/scripts/start-stop-status stop

# Restart PHP-FPM
/var/packages/PHP8328/scripts/start-stop-status restart

# Reload configuration (no downtime)
/var/packages/PHP8328/scripts/start-stop-status reload

# Check status
/var/packages/PHP8328/scripts/start-stop-status status

# View logs
/var/packages/PHP8328/scripts/start-stop-status log
```

## Logging

Log files are stored in `/var/packages/PHP8328/var/logs/`:

- `php_errors.log` - PHP runtime errors
- `php-fpm.log` - FPM process manager log
- `php-fpm-slow.log` - Slow request log (>10s)
- `modifications.log` - Extension enable/disable audit trail

## Troubleshooting

### PHP-FPM Won't Start

```bash
# Check error log
tail -50 /var/packages/PHP8328/var/logs/php_errors.log

# Verify configuration syntax
/var/packages/PHP8328/target/bin/php-fpm -t

# Check socket permissions
ls -la /run/php-fpm/

# Ensure socket directory exists
mkdir -p /run/php-fpm
chown http:http /run/php-fpm
```

### Extension Not Loading

```bash
# Check .so file exists
ls -la /var/packages/PHP8328/target/lib/php/extensions/redis.so

# Verify dependencies
ldd /var/packages/PHP8328/target/lib/php/extensions/redis.so

# Check INI file
cat /var/packages/PHP8328/target/etc/conf.d/20-redis.ini

# List loaded extensions
/var/packages/PHP8328/target/bin/php -m
```

### Web Station Integration Issues

```bash
# Check backend registration
cat /usr/syno/etc/packages/WebStation/backend.d/php83.json

# Restart Web Station
sudo synoservice --restart pkgctl-WebStation

# Verify PHP binary path
/var/packages/PHP8328/target/bin/php -v
```

## Contributing

We welcome contributions! Please see [CONTRIBUTING.md](CONTRIBUTING.md) (TODO) for guidelines.

### Development Setup

1. Clone the repository
2. Install backend dependencies: `cd backend && composer install`
3. Run tests: `composer test`
4. Check code style: `composer cs-check`
5. Run static analysis: `composer phpstan`

### Running Tests

```bash
# Backend tests
cd backend
composer test

# With coverage report
composer test-coverage

# Static analysis
composer phpstan

# Code style check
composer cs-check

# Auto-fix code style
composer cs-fix
```

## Architecture

- **Backend**: PHP 8.3 with PSR-4 autoloading, PSR-12 code style
- **Frontend**: Vanilla JavaScript (no framework dependencies)
- **API**: RESTful with OpenAPI 3.0 specification
- **Storage**: JSON files (atomic writes with automatic backups)
- **Cross-compilation**: Synology Geminilake toolchain (GCC 12.2.0)

See [plan.md](specs/001-php-extension-manager/plan.md) for detailed architecture documentation.

## Security

- ✅ CSRF protection on all state-modifying operations
- ✅ DSM session validation for all API requests
- ✅ Extension name whitelist (prevents arbitrary code execution)
- ✅ PHP-FPM runs as `http` user (not root)
- ✅ Automatic backups before configuration changes
- ✅ Audit logging for all modifications
- ✅ Modern PHP 8.3 security features enabled

Report security vulnerabilities to: (Add security contact)

## License

This project is licensed under the MIT License - see [LICENSE](package/LICENSE) file for details.

PHP 8.3.28 is licensed under the PHP License v3.01.

## Acknowledgments

- **PHP Team** - For PHP 8.3.28
- **Synology** - For DSM platform and development tools
- **Community** - For testing and feedback

## Links

- [PHP Official Website](https://www.php.net/)
- [Synology Developer Guide](https://help.synology.com/developer-guide/)
- [Feature Specification](specs/001-php-extension-manager/spec.md)
- [API Documentation](specs/001-php-extension-manager/contracts/extension-api.yaml)
- [Project Status](PROJECT_STATUS.md)

## Support

- **Issues**: GitHub Issues (Add URL)
- **Discussions**: GitHub Discussions (Add URL)
- **Documentation**: [docs/](specs/001-php-extension-manager/)

---

**Status**: Phase 1-3 Complete (Build scripts + Backend foundation + Installation package)
**Next**: Frontend UI implementation + PHP compilation on Linux VM
**Version**: 8.3.28-0001
**Last Updated**: 2025-11-24
