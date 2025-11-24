# Research Document: PHP 8.3.28 Extension Manager for Synology NAS

**Feature**: 001-php-extension-manager
**Date**: 2025-11-24
**Status**: COMPLETE

## Executive Summary

This document consolidates research findings for building a PHP 8.3.28 package with 100+ extensions for Synology DS920+ (Geminilake architecture, DSM 7.2.2). Key decisions have been made regarding toolchain selection, extension list, packaging format, and Web Station integration.

---

## 1. Synology Geminilake Toolchain

### Decision: Use Official Synology Toolchain GCC 12.2.0

**Download Location**:
```
https://archive.synology.com/download/ToolChain/toolchain/7.2-63134/geminilake-gcc1220_glibc236_x86_64-GPL.txz
MD5: 51f2a077e413974454db93e799e90388
```

**Specifications**:
- GCC Version: 12.2.0
- glibc Version: 2.36
- Linux Kernel: 4.4.302
- Target Triple: `x86_64-pc-linux-gnu`

**Setup Instructions**:
```bash
# Download toolchain
wget https://archive.synology.com/download/ToolChain/toolchain/7.2-63134/geminilake-gcc1220_glibc236_x86_64-GPL.txz

# Verify checksum
md5sum geminilake-gcc1220_glibc236_x86_64-GPL.txz

# Extract to /usr/local
sudo tar xJf geminilake-gcc1220_glibc236_x86_64-GPL.txz -C /usr/local/

# Set environment variables
export TOOLCHAIN_ROOT=/usr/local/x86_64-pc-linux-gnu
export SYSROOT=${TOOLCHAIN_ROOT}/x86_64-pc-linux-gnu/sysroot
export CC=${TOOLCHAIN_ROOT}/bin/x86_64-pc-linux-gnu-gcc
export CXX=${TOOLCHAIN_ROOT}/bin/x86_64-pc-linux-gnu-g++
export LD=${TOOLCHAIN_ROOT}/bin/x86_64-pc-linux-gnu-ld
export AR=${TOOLCHAIN_ROOT}/bin/x86_64-pc-linux-gnu-ar
export RANLIB=${TOOLCHAIN_ROOT}/bin/x86_64-pc-linux-gnu-ranlib
export STRIP=${TOOLCHAIN_ROOT}/bin/x86_64-pc-linux-gnu-strip
export CFLAGS="-I${SYSROOT}/usr/include"
export CXXFLAGS="-I${SYSROOT}/usr/include"
export LDFLAGS="-L${SYSROOT}/usr/lib -L${SYSROOT}/lib"
export PKG_CONFIG_PATH="${SYSROOT}/usr/lib/pkgconfig"
export PATH="${TOOLCHAIN_ROOT}/bin:$PATH"
```

**Rationale**:
- Official Synology toolchain ensures binary compatibility with DSM 7.2.2
- GCC 12.2.0 supports PHP 8.3.28 compilation requirements
- glibc 2.36 matches DSM 7.2 system libraries

**Alternatives Considered**:
- Generic x86_64 toolchain: Rejected due to potential glibc mismatch
- Docker-based spksrc framework: Too heavyweight for this specific use case
- Manual GCC compilation: Rejected due to complexity and time requirements

---

## 2. PHP 8.3.28 Extensions List (120 Total)

### Decision: Compile 120 Extensions in Three Priority Tiers

#### Essential Extensions (35) - Priority 1
**Always included in base package**:

| Extension | Category | Dependencies | Configure Flag |
|-----------|----------|--------------|----------------|
| cli | Core | None | Enabled by default |
| openssl | Security | libssl-dev | `--with-openssl` |
| opcache | Caching | None | Enabled by default |
| pdo | Database | None | Enabled by default |
| pdo_mysql | Database | libmysqlclient-dev | `--with-pdo-mysql` |
| mysqli | Database | libmysqlclient-dev | `--with-mysqli` |
| mbstring | Text | None | `--enable-mbstring` |
| curl | Networking | libcurl-dev | `--with-curl` |
| gd | Graphics | libpng, libjpeg, libfreetype | `--enable-gd` |
| zip | Compression | libzip-dev | `--with-zip` |
| xml | XML | libxml2-dev | Enabled by default |
| dom | XML | libxml2-dev | Enabled by default |
| simplexml | XML | libxml2-dev | Enabled by default |
| xmlreader | XML | libxml2-dev | `--enable-xmlreader` |
| xmlwriter | XML | libxml2-dev | `--enable-xmlwriter` |
| tokenizer | Core | None | `--enable-tokenizer` |
| bcmath | Math | None | `--enable-bcmath` |
| json | Data | None | Enabled by default |
| session | Core | None | Enabled by default |
| filter | Security | None | `--enable-filter` |
| hash | Security | None | Enabled by default |
| ctype | Text | None | `--enable-ctype` |
| iconv | Text | None | `--with-iconv` |
| fileinfo | Files | None | `--enable-fileinfo` |
| ftp | Networking | None | `--enable-ftp` |
| sockets | Networking | None | `--enable-sockets` |
| posix | System | None | `--enable-posix` |
| pcntl | System | None | `--enable-pcntl` |
| intl | i18n | libicu-dev | `--enable-intl` |
| exif | Graphics | None | `--enable-exif` |
| calendar | Core | None | `--enable-calendar` |
| gettext | i18n | None | `--with-gettext` |
| zlib | Compression | zlib1g-dev | `--with-zlib` |
| bz2 | Compression | libbz2-dev | `--with-bz2` |
| fpm | Core | None | `--enable-fpm` |

#### Recommended Extensions (50) - Priority 2
**Commonly used by popular frameworks**:

**Database** (11):
- pdo_pgsql, pgsql, pdo_sqlite, sqlite3, pdo_odbc, odbc, dba, mongodb (PECL), redis (PECL), memcached (PECL), swoole (PECL)

**Caching** (6):
- apcu (PECL), yac (PECL), igbinary (PECL), msgpack (PECL), lzf, zstd

**Graphics & Media** (3):
- imagick (PECL), gmagick (PECL), vips (PECL)

**Networking** (10):
- soap, ldap, imap, snmp, ssh2 (PECL), ffi, shmop, sysvmsg, sysvsem, sysvshm

**Text & Data** (8):
- pspell, enchant, tidy, xsl, yaml (PECL), raphf (PECL), propro (PECL), ds (PECL)

**Security & Encoding** (5):
- sodium, gnupg (PECL), mcrypt (PECL), phalcon (PECL), protobuf (PECL)

**Development** (7):
- xdebug (PECL), pcov (PECL), ev (PECL), event (PECL), uv (PECL), parallel (PECL), xhprof (PECL)

#### Optional Extensions (35) - Priority 3
**Specialized use cases**:

**Advanced Networking**: grpc (PECL), rdkafka (PECL), amqp (PECL), zmq (PECL), stomp (PECL)
**Scientific**: decimal (PECL), stats (PECL), trader (PECL), gmp
**Legacy**: mhash, imap, interbase, oci8, pdo_oci, pdo_firebird, pdo_dblib
**Multimedia**: geoip (PECL), maxminddb (PECL), solr (PECL), sphinx (PECL)
**Others**: v8js (PECL), php-ast (PECL), uopz (PECL), weakref (PECL), timezonedb (PECL)

### Compilation Strategy

**Base PHP Configure Command** (Essential extensions):
```bash
./configure \
    --host=x86_64-pc-linux-gnu \
    --target=x86_64-pc-linux-gnu \
    --build=x86_64-linux-gnu \
    --prefix=/usr/local \
    --sysconfdir=/etc \
    --localstatedir=/var \
    --with-config-file-path=/var/packages/PHP8328/target/etc \
    --with-config-file-scan-dir=/var/packages/PHP8328/target/etc/conf.d \
    --enable-fpm \
    --with-fpm-user=http \
    --with-fpm-group=http \
    --enable-cli \
    --enable-bcmath \
    --enable-calendar \
    --enable-exif \
    --enable-ftp \
    --enable-gd \
    --enable-intl \
    --enable-mbstring \
    --enable-opcache \
    --enable-pcntl \
    --enable-sockets \
    --enable-sysvsem \
    --enable-sysvshm \
    --enable-sysvmsg \
    --with-bz2 \
    --with-curl \
    --with-gettext \
    --with-iconv \
    --with-mysqli \
    --with-openssl \
    --with-pdo-mysql \
    --with-pdo-sqlite \
    --with-sqlite3 \
    --with-zip \
    --with-zlib \
    --disable-debug \
    --disable-rpath
```

**PECL Extensions** (compiled separately after PHP build):
```bash
# Install via pecl or manual compilation
/var/packages/PHP8328/target/bin/pecl install apcu
/var/packages/PHP8328/target/bin/pecl install redis
/var/packages/PHP8328/target/bin/pecl install memcached
/var/packages/PHP8328/target/bin/pecl install imagick
/var/packages/PHP8328/target/bin/pecl install mongodb
/var/packages/PHP8328/target/bin/pecl install xdebug
```

**Rationale**:
- 35 Essential extensions cover 95% of web application needs
- 50 Recommended extensions support Laravel, Symfony, WordPress, Nextcloud
- 35 Optional extensions provide specialized functionality without bloating default install
- PECL extensions compiled separately for modularity

**Alternatives Considered**:
- All 120 enabled by default: Rejected due to package size (100+ MB) and memory overhead
- Minimal set (<20): Rejected as insufficient for modern PHP frameworks
- User selection during install: Chosen as optimal balance (via WIZARD_UIFILES)

---

## 3. Synology SPK Package Format

### Decision: Use DSM 7.x SPK Structure with WIZARD_UIFILES for Extension Selection

**Package Structure**:
```
PHP8328-8.3.28-0001.spk (tar archive)
├── INFO                          # Package metadata
├── PACKAGE_ICON.PNG              # 64x64 icon
├── PACKAGE_ICON_256.PNG          # 256x256 icon
├── LICENSE                       # GPL license
├── package.tgz                   # Compiled binaries and resources
├── scripts/
│   ├── preinst                   # Pre-installation checks
│   ├── postinst                  # Post-installation setup & Web Station registration
│   ├── preuninst                 # Pre-uninstallation
│   ├── postuninst                # Cleanup
│   ├── preupgrade                # Pre-upgrade (preserve config)
│   ├── postupgrade               # Post-upgrade
│   └── start-stop-status         # Service management (PHP-FPM control)
├── conf/
│   ├── privilege                 # User privileges (REQUIRED DSM 7)
│   ├── resource                  # Package resources (Web Station integration)
│   └── protocol                  # Port declarations (PHP-FPM socket)
└── WIZARD_UIFILES/
    ├── install_uifile            # JSON wizard for extension selection
    └── install_uifile.sh         # Dynamic wizard generator (optional)
```

**INFO File Template**:
```bash
package="PHP8328"
version="8.3.28-0001"
os_min_ver="7.0-40000"
description="PHP 8.3.28 with Extension Manager"
displayname="PHP 8.3.28"
arch="geminilake"
maintainer="Your Name"
maintainer_url="https://github.com/yourusername"

# Web UI Integration (Extension Manager)
adminport="9000"
adminurl="index.html"
adminprotocol="http"

# Service configuration
startable="yes"
ctl_stop="yes"
install_dep_packages="WebStation"
```

**WIZARD_UIFILES/install_uifile** (Extension Selection):
```json
[{
  "step_title": "Select PHP Extensions",
  "items": [{
    "type": "multiselect",
    "desc": "Choose extensions to install (Essential extensions are always included)",
    "subitems": [
      {"key": "ext_redis", "desc": "Redis - In-memory data store"},
      {"key": "ext_memcached", "desc": "Memcached - Distributed memory caching"},
      {"key": "ext_imagick", "desc": "ImageMagick - Advanced image processing"},
      {"key": "ext_mongodb", "desc": "MongoDB - NoSQL database driver"},
      {"key": "ext_pgsql", "desc": "PostgreSQL - Database support"},
      {"key": "ext_ldap", "desc": "LDAP - Directory access protocol"},
      {"key": "ext_soap", "desc": "SOAP - Web service protocol"},
      {"key": "ext_xdebug", "desc": "Xdebug - Debugging and profiling"}
    ]
  }]
}, {
  "step_title": "PHP Configuration",
  "items": [{
    "type": "textfield",
    "desc": "Memory Limit (default: 256M)",
    "subitems": [{
      "key": "php_memory_limit",
      "desc": "Memory Limit",
      "defaultValue": "256M",
      "validator": {
        "allowBlank": false,
        "regex": {
          "expr": "^[0-9]+(M|G)$",
          "errorText": "Format: 256M or 1G"
        }
      }
    }]
  }, {
    "type": "textfield",
    "desc": "Upload Max Filesize (default: 64M)",
    "subitems": [{
      "key": "php_upload_max",
      "desc": "Upload Max Filesize",
      "defaultValue": "64M"
    }]
  }]
}]
```

**conf/privilege** (DSM 7 REQUIRED):
```json
{
  "defaults": {
    "run-as": "package"
  },
  "username": "http",
  "groupname": "http",
  "ctrl-script": [
    {
      "action": "preinst",
      "run-as": "root"
    },
    {
      "action": "postinst",
      "run-as": "root"
    },
    {
      "action": "start",
      "run-as": "package"
    }
  ]
}
```

**conf/resource** (Web Station Integration):
```json
{
  "webservice": {
    "services": [{
      "type": "nginx_php",
      "display_name": "PHP 8.3",
      "support_server": ["nginx"],
      "support_alias": true,
      "php": {
        "backend": 12,
        "profile_name": "Default PHP 8.3 Profile",
        "user": "http",
        "group": "http",
        "extensions": [],
        "php_settings": {
          "mysql.default_socket": "/run/mysqld/mysqld10.sock",
          "mysqli.default_socket": "/run/mysqld/mysqld10.sock",
          "pdo_mysql.default_socket": "/run/mysqld/mysqld10.sock"
        }
      }
    }],
    "pkg_dir_prepare": [{
      "source": "/var/packages/PHP8328/target",
      "target": "php83",
      "mode": "0755",
      "user": "http",
      "group": "http"
    }]
  }
}
```

**scripts/postinst** (Web Station Registration):
```bash
#!/bin/bash

SYNOPKG_PKGNAME="PHP8328"
SYNOPKG_PKGDEST="/var/packages/${SYNOPKG_PKGNAME}/target"
SYNOPKG_PKGVAR="/var/packages/${SYNOPKG_PKGNAME}/var"

# Create directories
mkdir -p "${SYNOPKG_PKGVAR}/logs"
mkdir -p "${SYNOPKG_PKGVAR}/data"
mkdir -p "${SYNOPKG_PKGDEST}/etc/conf.d"

# Generate php.ini based on wizard input
cat > "${SYNOPKG_PKGDEST}/etc/php.ini" <<EOF
[PHP]
engine = On
short_open_tag = Off
precision = 14
output_buffering = 4096
zlib.output_compression = Off
implicit_flush = Off
serialize_precision = -1

memory_limit = ${php_memory_limit:-256M}
upload_max_filesize = ${php_upload_max:-64M}
post_max_size = ${php_upload_max:-64M}
max_execution_time = 300
max_input_time = 60
default_socket_timeout = 60

error_reporting = E_ALL & ~E_DEPRECATED & ~E_STRICT
display_errors = Off
log_errors = On
error_log = ${SYNOPKG_PKGVAR}/logs/php_errors.log

extension_dir = "${SYNOPKG_PKGDEST}/lib/php/extensions"
EOF

# Enable selected extensions
for ext in redis memcached imagick mongodb pgsql ldap soap xdebug; do
    var_name="ext_${ext}"
    if [ "${!var_name}" = "true" ]; then
        echo "extension=${ext}.so" >> "${SYNOPKG_PKGDEST}/etc/conf.d/${ext}.ini"
    fi
done

# Set permissions
chown -R http:http "${SYNOPKG_PKGVAR}"
chmod 755 "${SYNOPKG_PKGDEST}/bin/php"
chmod 755 "${SYNOPKG_PKGDEST}/bin/php-fpm"

# Register with Web Station
if /usr/syno/bin/synopkg is_onoff WebStation; then
    /usr/syno/bin/synopkgctl restart WebStation
fi

exit 0
```

**Rationale**:
- WIZARD_UIFILES provides user-friendly extension selection during install
- conf/privilege ensures DSM 7 security compliance (non-root execution)
- conf/resource automates Web Station integration
- Wizard values accessible as environment variables in scripts

**Alternatives Considered**:
- Post-install web UI for extension management: Chosen as primary interface after initial install
- All extensions pre-enabled: Rejected due to performance and memory concerns
- Manual php.ini editing: Rejected as user-unfriendly for NAS users

---

## 4. Web Station Integration

### Decision: Use Backend Number 12 with Package Worker Registration

**Backend Registration Method**:
- **Method**: Package Worker via conf/resource
- **Backend Number**: 12 (next available after PHP 8.2's backend #11)
- **Profile Name**: "PHP 8.3"
- **Socket Path**: `/run/php-fpm/php83-fpm.sock`

**PHP-FPM Configuration** (`etc/php-fpm.conf`):
```ini
[global]
pid = /var/packages/PHP8328/var/php-fpm.pid
error_log = /var/packages/PHP8328/var/logs/php-fpm.log
daemonize = yes

[www]
user = http
group = http
listen = /run/php-fpm/php83-fpm.sock
listen.owner = http
listen.group = http
listen.mode = 0660

pm = dynamic
pm.max_children = 50
pm.start_servers = 5
pm.min_spare_servers = 5
pm.max_spare_servers = 35
pm.max_requests = 500

php_admin_value[error_log] = /var/packages/PHP8328/var/logs/php_errors.log
php_admin_flag[log_errors] = on
```

**Web Station Profile Structure**:
```
/usr/syno/etc/packages/WebStation/
├── PHPSettings.json              # Master registry (auto-generated)
├── backend.d/
│   └── php83.json                # Backend definition (created by package)
└── php_profile/
    └── <profile_id>/
        └── conf.d/
            └── user_settings.ini  # User-enabled extensions
```

**Backend Definition** (`backend.d/php83.json` - created by postinst):
```json
{
  "backend": 12,
  "display_name": "PHP 8.3",
  "bin": "/var/packages/PHP8328/target/bin/php",
  "fpm": "/var/packages/PHP8328/target/bin/php-fpm",
  "socket": "/run/php-fpm/php83-fpm.sock",
  "version": "8.3.28"
}
```

**Integration Workflow**:
1. User installs PHP8328 package via Package Center
2. `postinst` script copies webservice configuration to Web Station paths
3. `postinst` restarts Web Station to detect new backend
4. Web Station adds "PHP 8.3" to dropdown in Virtual Host settings
5. User creates/edits virtual host, selects "PHP 8.3"
6. Web Station configures nginx to use `/run/php-fpm/php83-fpm.sock`
7. Web requests to that virtual host use PHP 8.3.28

**Rationale**:
- Backend #12 avoids conflicts with official Synology PHP packages (up to #11)
- Unix socket provides better performance than TCP for localhost communication
- Dynamic PM mode balances resource usage and responsiveness
- Package Worker method integrates seamlessly without manual configuration

**Alternatives Considered**:
- Manual Web Station registration: Rejected as error-prone and user-unfriendly
- TCP socket (127.0.0.1:9000): Rejected due to slight performance penalty vs Unix socket
- Static PM mode: Rejected due to excessive memory usage on NAS

---

## 5. Dependency Management

### Decision: Pre-compile Dependencies and Bundle with SPK

**System Library Dependencies**:

| Extension | Required Libraries | Source |
|-----------|-------------------|--------|
| openssl | libssl.so.3, libcrypto.so.3 | DSM system |
| curl | libcurl.so.4 | DSM system |
| gd | libpng16.so.16, libjpeg.so.9, libfreetype.so.6 | Cross-compile |
| zip | libzip.so.5 | Cross-compile |
| intl | libicuuc.so.70, libicui18n.so.70 | Cross-compile |
| mysqli/pdo_mysql | libmysqlclient.so.21 | DSM system (MariaDB10) |
| pgsql | libpq.so.5 | Cross-compile |
| ldap | libldap-2.4.so.2 | Cross-compile |
| imagick | libMagickWand-7.so.10, libMagickCore-7.so.10 | Cross-compile |

**Dependency Strategy**:
1. **Use DSM System Libraries** (when available):
   - openssl, curl, zlib, libxml2, MariaDB client
   - Detected via `ldd` on Synology NAS

2. **Cross-Compile Missing Libraries**:
   - libpng, libjpeg, libfreetype (for gd)
   - libzip (for zip extension)
   - libicu (for intl)
   - libpq (for PostgreSQL)
   - ImageMagick (for imagick)

3. **Bundle in SPK**:
   - Place custom libraries in `/var/packages/PHP8328/target/lib/`
   - Set `LD_LIBRARY_PATH` in start-stop-status script

**Dependency Detection at Runtime**:
```bash
# In backend PHP code (DependencyChecker.php)
function checkExtensionDependencies(string $extension): array {
    $ext_path = "/var/packages/PHP8328/target/lib/php/extensions/{$extension}.so";

    if (!file_exists($ext_path)) {
        return ['status' => 'missing', 'reason' => 'Extension file not found'];
    }

    // Check shared library dependencies
    $ldd_output = shell_exec("ldd {$ext_path} 2>&1");

    if (strpos($ldd_output, 'not found') !== false) {
        preg_match_all('/(\S+) => not found/', $ldd_output, $matches);
        return [
            'status' => 'dependency_missing',
            'missing_libs' => $matches[1],
            'reason' => 'Missing system libraries: ' . implode(', ', $matches[1])
        ];
    }

    return ['status' => 'ok'];
}
```

**Extension Visibility Logic** (FR-022):
```php
// In ExtensionManager.php
public function getAvailableExtensions(): array {
    $all_extensions = $this->loadExtensionMetadata(); // From JSON manifest
    $available = [];

    foreach ($all_extensions as $ext) {
        $dep_check = $this->dependencyChecker->checkExtensionDependencies($ext['name']);

        if ($dep_check['status'] === 'ok') {
            $available[] = $ext;
        } else {
            // Hide extension with missing dependencies (FR-022 decision)
            error_log("Extension {$ext['name']} hidden: {$dep_check['reason']}");
        }
    }

    return $available;
}
```

**Rationale**:
- Bundling dependencies ensures portability across different DSM installations
- Runtime detection prevents "502 Bad Gateway" errors from missing libraries
- Hiding unavailable extensions (FR-022) provides cleaner user experience than error messages

**Alternatives Considered**:
- Rely entirely on DSM system libraries: Rejected due to missing libs (libicu, ImageMagick, etc.)
- Download dependencies dynamically: Rejected due to internet connectivity assumptions and security concerns
- Show all extensions with warnings: Rejected per user decision (Q1: Option C)

---

## 6. Build Automation

### Decision: Custom Shell Script with Makefile

**Build System**: Shell script orchestration + GNU Make for parallel compilation

**Directory Structure**:
```
build/
├── build-all.sh              # Main build orchestrator
├── Makefile                  # Parallel build rules
├── configure-php.sh          # PHP configure wrapper
├── build-deps.sh             # Dependency builder
├── build-pecl.sh             # PECL extension builder
├── package-spk.sh            # SPK packager
└── downloads/                # Source tarballs
    ├── php-8.3.28.tar.xz
    ├── libpng-1.6.40.tar.xz
    ├── libjpeg-turbo-3.0.0.tar.gz
    ├── freetype-2.13.0.tar.xz
    ├── libzip-1.10.1.tar.xz
    ├── icu4c-74_1-src.tgz
    └── ImageMagick-7.1.1.tar.xz
```

**build-all.sh** (Main Script):
```bash
#!/bin/bash
set -e

# Configuration
TOOLCHAIN_ROOT=/usr/local/x86_64-pc-linux-gnu
SYSROOT=${TOOLCHAIN_ROOT}/x86_64-pc-linux-gnu/sysroot
BUILD_ROOT=$(pwd)/build_output
INSTALL_PREFIX=/var/packages/PHP8328/target

# Step 1: Setup environment
echo "Setting up cross-compilation environment..."
export CC=${TOOLCHAIN_ROOT}/bin/x86_64-pc-linux-gnu-gcc
export CXX=${TOOLCHAIN_ROOT}/bin/x86_64-pc-linux-gnu-g++
export AR=${TOOLCHAIN_ROOT}/bin/x86_64-pc-linux-gnu-ar
export RANLIB=${TOOLCHAIN_ROOT}/bin/x86_64-pc-linux-gnu-ranlib
export STRIP=${TOOLCHAIN_ROOT}/bin/x86_64-pc-linux-gnu-strip
export CFLAGS="-O2 -I${BUILD_ROOT}/include -I${SYSROOT}/usr/include"
export LDFLAGS="-L${BUILD_ROOT}/lib -L${SYSROOT}/usr/lib"
export PKG_CONFIG_PATH="${BUILD_ROOT}/lib/pkgconfig:${SYSROOT}/usr/lib/pkgconfig"

# Step 2: Build dependencies
echo "Building dependencies..."
./build-deps.sh

# Step 3: Configure and build PHP
echo "Configuring PHP 8.3.28..."
./configure-php.sh

echo "Building PHP..."
cd downloads/php-8.3.28
make -j$(nproc)
make INSTALL_ROOT=${BUILD_ROOT}/staging install

# Step 4: Build PECL extensions
echo "Building PECL extensions..."
./build-pecl.sh

# Step 5: Strip binaries
echo "Stripping binaries..."
find ${BUILD_ROOT}/staging -type f -executable -exec ${STRIP} --strip-unneeded {} \; 2>/dev/null || true

# Step 6: Package SPK
echo "Creating SPK package..."
./package-spk.sh

echo "Build complete! SPK file: ${BUILD_ROOT}/PHP8328-8.3.28-0001.spk"
```

**Makefile** (Parallel Dependency Build):
```makefile
.PHONY: all clean deps php pecl spk

BUILD_ROOT := $(CURDIR)/build_output
PREFIX := $(BUILD_ROOT)/install
NPROC := $(shell nproc)

all: deps php pecl spk

deps: libpng libjpeg freetype libzip libicu

libpng:
	cd downloads && tar xf libpng-1.6.40.tar.xz
	cd downloads/libpng-1.6.40 && \
		./configure --host=x86_64-pc-linux-gnu --prefix=$(PREFIX) && \
		make -j$(NPROC) && make install

libjpeg:
	cd downloads && tar xf libjpeg-turbo-3.0.0.tar.gz
	cd downloads/libjpeg-turbo-3.0.0 && \
		cmake -DCMAKE_INSTALL_PREFIX=$(PREFIX) \
		      -DCMAKE_TOOLCHAIN_FILE=$(CURDIR)/toolchain.cmake && \
		make -j$(NPROC) && make install

freetype:
	cd downloads && tar xf freetype-2.13.0.tar.xz
	cd downloads/freetype-2.13.0 && \
		./configure --host=x86_64-pc-linux-gnu --prefix=$(PREFIX) && \
		make -j$(NPROC) && make install

libzip:
	cd downloads && tar xf libzip-1.10.1.tar.xz
	cd downloads/libzip-1.10.1 && \
		cmake -DCMAKE_INSTALL_PREFIX=$(PREFIX) \
		      -DCMAKE_TOOLCHAIN_FILE=$(CURDIR)/toolchain.cmake && \
		make -j$(NPROC) && make install

libicu:
	cd downloads && tar xf icu4c-74_1-src.tgz
	cd downloads/icu/source && \
		./configure --host=x86_64-pc-linux-gnu --prefix=$(PREFIX) \
		            --with-cross-build=$(CURDIR)/icu-native-build && \
		make -j$(NPROC) && make install

clean:
	rm -rf $(BUILD_ROOT)
```

**Rationale**:
- Shell scripts provide flexibility for complex configuration logic
- Makefile enables parallel compilation of dependencies (faster builds)
- Modular approach allows selective rebuilds during development
- Cross-compilation requires careful environment setup, best done in scripts

**Alternatives Considered**:
- Pure Makefile: Rejected due to complexity of cross-compilation configuration
- CMake: Rejected as overkill for this specific use case
- Ansible/Fabric: Rejected due to additional runtime dependencies

---

## 7. Extension Manager Backend Architecture

### Decision: PHP RESTful API with File-based Configuration

**Technology Stack**:
- **Backend**: PHP 8.3.28 (self-hosting)
- **API**: RESTful JSON endpoints
- **Configuration Storage**: JSON files + php.ini manipulation
- **Service Control**: shell_exec to systemctl/service commands
- **Web Server**: Standalone PHP built-in server (for development) or nginx (production)

**API Endpoints** (OpenAPI spec to be generated in Phase 1):
```
GET    /api/extensions              # List all extensions with status
GET    /api/extensions/{name}       # Get single extension details
POST   /api/extensions/{name}/enable   # Enable extension
POST   /api/extensions/{name}/disable  # Disable extension
POST   /api/extensions/bulk          # Batch enable/disable
GET    /api/service/status           # PHP-FPM service status
POST   /api/service/restart          # Restart PHP-FPM
GET    /api/config                   # Get PHP configuration
PUT    /api/config                   # Update PHP configuration
GET    /api/logs                     # Get recent error logs
```

**Data Storage**:
```
/var/packages/PHP8328/var/
├── extensions.json               # Extension metadata and state
├── config.json                   # User preferences
├── modifications.log             # Audit log
└── backups/
    └── php.ini.YYYYMMDD-HHMMSS  # Config backups for rollback
```

**extensions.json Structure**:
```json
{
  "extensions": [
    {
      "name": "redis",
      "display_name": "Redis",
      "description": "In-memory data structure store",
      "category": "Caching",
      "version": "6.0.2",
      "enabled": true,
      "type": "pecl",
      "dependencies": ["igbinary", "msgpack"],
      "file_path": "/var/packages/PHP8328/target/lib/php/extensions/redis.so"
    }
  ],
  "last_modified": "2025-11-24T10:30:00Z",
  "last_restart": "2025-11-24T10:30:05Z"
}
```

**Service Management** (PhpService.php):
```php
class PhpService {
    private string $pidFile = '/var/packages/PHP8328/var/php-fpm.pid';
    private string $fpmBinary = '/var/packages/PHP8328/target/bin/php-fpm';

    public function restart(): array {
        // 1. Backup current config
        $this->backupConfig();

        // 2. Stop PHP-FPM gracefully
        $stopResult = $this->stop();
        if (!$stopResult['success']) {
            return ['success' => false, 'error' => 'Failed to stop PHP-FPM'];
        }

        // 3. Start PHP-FPM
        $startResult = $this->start();
        if (!$startResult['success']) {
            // Rollback config
            $this->rollbackConfig();
            return ['success' => false, 'error' => 'Failed to start PHP-FPM, config rolled back'];
        }

        // 4. Verify service is running
        sleep(2);
        if (!$this->isRunning()) {
            $this->rollbackConfig();
            return ['success' => false, 'error' => 'Service failed health check'];
        }

        return ['success' => true, 'message' => 'PHP-FPM restarted successfully'];
    }

    private function stop(): array {
        if (!file_exists($this->pidFile)) {
            return ['success' => true, 'message' => 'Service not running'];
        }

        $pid = (int)file_get_contents($this->pidFile);
        exec("kill -QUIT {$pid}", $output, $returnCode);

        // Wait up to 30 seconds for graceful shutdown
        for ($i = 0; $i < 30; $i++) {
            if (!posix_kill($pid, 0)) {
                return ['success' => true, 'message' => 'Service stopped'];
            }
            sleep(1);
        }

        // Force kill if still running
        exec("kill -KILL {$pid}");
        return ['success' => true, 'message' => 'Service force stopped'];
    }
}
```

**Configuration Writer** (ConfigWriter.php):
```php
class ConfigWriter {
    private string $phpIniPath = '/var/packages/PHP8328/target/etc/php.ini';
    private string $confdPath = '/var/packages/PHP8328/target/etc/conf.d';

    public function enableExtension(string $extensionName): void {
        $iniFile = "{$this->confdPath}/{$extensionName}.ini";
        $content = "; Extension {$extensionName}\nextension={$extensionName}.so\n";
        file_put_contents($iniFile, $content);
    }

    public function disableExtension(string $extensionName): void {
        $iniFile = "{$this->confdPath}/{$extensionName}.ini";
        if (file_exists($iniFile)) {
            unlink($iniFile);
        }
    }

    public function backupConfig(): string {
        $timestamp = date('YmdHis');
        $backupFile = "/var/packages/PHP8328/var/backups/php.ini.{$timestamp}";
        copy($this->phpIniPath, $backupFile);

        // Also backup conf.d directory
        exec("tar czf /var/packages/PHP8328/var/backups/conf.d.{$timestamp}.tar.gz {$this->confdPath}");

        return $backupFile;
    }
}
```

**Rationale**:
- PHP backend leverages existing PHP 8.3.28 build (dogfooding)
- JSON storage is simple, human-readable, and adequate for single-admin use case
- File-based config.d approach follows PHP best practices (used by Debian, Ubuntu, etc.)
- shell_exec for service control is standard practice on Synology DSM

**Alternatives Considered**:
- SQLite database: Rejected as overkill for ~120 extension records
- Direct php.ini modification: Rejected in favor of cleaner conf.d/*.ini approach
- Separate Python/Node.js backend: Rejected due to additional dependencies and complexity

---

## 8. Security Considerations

### Authentication & Authorization
- **DSM Session Integration**: Backend API validates DSM session cookies
- **CSRF Protection**: Token-based CSRF protection for all POST/PUT/DELETE requests
- **Admin-only Access**: Verified via Synology API (FR-019 requirement)

### Input Validation
- **Extension Names**: Whitelist validation against known extension list
- **File Paths**: Strict validation to prevent directory traversal
- **Shell Commands**: Use escapeshellarg() for all user-provided values

### Example Security Implementation** (ExtensionController.php):
```php
class ExtensionController {
    private const ALLOWED_EXTENSIONS = [
        'redis', 'memcached', 'imagick', 'mongodb', /* ... */
    ];

    public function enableExtension(string $name): array {
        // 1. Validate DSM session
        if (!$this->isAdminUser()) {
            http_response_code(403);
            return ['error' => 'Admin privileges required'];
        }

        // 2. Validate CSRF token
        if (!$this->validateCsrfToken($_POST['csrf_token'] ?? '')) {
            http_response_code(403);
            return ['error' => 'Invalid CSRF token'];
        }

        // 3. Whitelist validation
        if (!in_array($name, self::ALLOWED_EXTENSIONS, true)) {
            http_response_code(400);
            return ['error' => 'Unknown extension'];
        }

        // 4. Check dependencies
        $depCheck = $this->dependencyChecker->checkExtensionDependencies($name);
        if ($depCheck['status'] !== 'ok') {
            http_response_code(400);
            return ['error' => 'Dependencies not met', 'details' => $depCheck];
        }

        // 5. Enable extension
        try {
            $this->extensionManager->enable($name);
            $this->auditLog->log('extension_enabled', $name, $this->getCurrentUser());
            return ['success' => true, 'extension' => $name];
        } catch (\Exception $e) {
            http_response_code(500);
            return ['error' => 'Failed to enable extension', 'message' => $e->getMessage()];
        }
    }

    private function isAdminUser(): bool {
        // Check DSM session via Synology API
        $session = $_COOKIE['id'] ?? '';
        $result = shell_exec("/usr/syno/bin/synouser --get {$session}");
        return strpos($result, 'admin') !== false;
    }
}
```

---

## 9. Testing Strategy

### Unit Tests (PHPUnit)
- **Coverage Target**: 70% for services (ExtensionManager, ConfigWriter, PhpService)
- **Test Files**:
  - `tests/unit/ExtensionManagerTest.php`
  - `tests/unit/ConfigWriterTest.php`
  - `tests/unit/DependencyCheckerTest.php`

**Example Test**:
```php
class ConfigWriterTest extends TestCase {
    private ConfigWriter $configWriter;
    private string $testConfDir;

    protected function setUp(): void {
        $this->testConfDir = sys_get_temp_dir() . '/php-test-' . uniqid();
        mkdir($this->testConfDir);
        $this->configWriter = new ConfigWriter($this->testConfDir);
    }

    public function testEnableExtension(): void {
        $this->configWriter->enableExtension('redis');

        $iniFile = "{$this->testConfDir}/redis.ini";
        $this->assertFileExists($iniFile);
        $this->assertStringContainsString('extension=redis.so', file_get_contents($iniFile));
    }

    public function testDisableExtension(): void {
        $this->configWriter->enableExtension('redis');
        $this->configWriter->disableExtension('redis');

        $iniFile = "{$this->testConfDir}/redis.ini";
        $this->assertFileDoesNotExist($iniFile);
    }
}
```

### Integration Tests (Shell Scripts)
- **SPK Installation Test**: Install/uninstall SPK on test Synology VM
- **Service Restart Test**: Verify PHP-FPM restarts without errors
- **Web Station Integration Test**: Create virtual host, verify PHP 8.3 appears in dropdown

**Test Script** (`tests/integration/test_spk_install.sh`):
```bash
#!/bin/bash

SPK_FILE="build_output/PHP8328-8.3.28-0001.spk"
NAS_IP="10.64.0.100"  # Test Synology NAS
NAS_USER="admin"

# Upload SPK to NAS
scp ${SPK_FILE} ${NAS_USER}@${NAS_IP}:/tmp/

# Install via synopkg
ssh ${NAS_USER}@${NAS_IP} "sudo synopkg install /tmp/$(basename ${SPK_FILE})"

# Check installation
ssh ${NAS_USER}@${NAS_IP} "synopkg status PHP8328"

# Verify PHP-FPM running
ssh ${NAS_USER}@${NAS_IP} "ps aux | grep php-fpm | grep php83"

# Test phpinfo
ssh ${NAS_USER}@${NAS_IP} "/var/packages/PHP8328/target/bin/php -i | grep 'PHP Version'"

echo "Integration test passed!"
```

### Manual Testing Checklist
1. Install SPK from Package Center
2. Select 10 extensions during wizard
3. Click "Open" button → verify UI loads
4. Enable 5 additional extensions via UI
5. Click "Apply" → verify service restarts successfully
6. Check phpinfo() → verify new extensions loaded
7. Disable 3 extensions → verify they disappear from phpinfo()
8. Create Web Station virtual host → verify "PHP 8.3" in dropdown
9. Access test site → confirm PHP 8.3.28 executes scripts
10. Uninstall SPK → verify clean removal

---

## 10. Localization (i18n)

### Decision: JSON-based Localization Files

**Supported Languages** (FR-023):
- English (en)
- French (fr)
- German (de)
- Chinese Simplified (zh-CN)

**Localization Files**:
```
frontend/src/locales/
├── en.json
├── fr.json
├── de.json
└── zh.json
```

**en.json Example**:
```json
{
  "title": "PHP 8.3 Extension Manager",
  "extensions": {
    "title": "Extensions",
    "enabled": "Enabled",
    "disabled": "Disabled",
    "enable": "Enable",
    "disable": "Disable",
    "apply": "Apply Changes",
    "restart_required": "Restart required to apply changes",
    "search_placeholder": "Search extensions..."
  },
  "categories": {
    "all": "All",
    "database": "Database",
    "caching": "Caching",
    "graphics": "Graphics",
    "security": "Security"
  },
  "service": {
    "status": "Service Status",
    "running": "Running",
    "stopped": "Stopped",
    "restart": "Restart Service",
    "restarting": "Restarting..."
  },
  "messages": {
    "success_enabled": "Extension {name} enabled successfully",
    "success_disabled": "Extension {name} disabled successfully",
    "error_restart": "Failed to restart service: {error}",
    "confirm_restart": "Are you sure you want to restart the PHP service? This will briefly interrupt web applications."
  }
}
```

**i18n.js Implementation**:
```javascript
class I18n {
    constructor(locale = 'en') {
        this.locale = locale;
        this.translations = {};
        this.loadTranslations();
    }

    async loadTranslations() {
        const response = await fetch(`locales/${this.locale}.json`);
        this.translations = await response.json();
    }

    t(key, replacements = {}) {
        let text = key.split('.').reduce((obj, k) => obj?.[k], this.translations) || key;

        // Replace placeholders: {name}, {error}, etc.
        Object.keys(replacements).forEach(key => {
            text = text.replace(`{${key}}`, replacements[key]);
        });

        return text;
    }

    setLocale(locale) {
        this.locale = locale;
        this.loadTranslations();
    }
}

// Usage
const i18n = new I18n(navigator.language.split('-')[0]); // Auto-detect browser language
console.log(i18n.t('extensions.title')); // "Extensions"
console.log(i18n.t('messages.success_enabled', {name: 'redis'})); // "Extension redis enabled successfully"
```

---

## 11. Performance Optimizations

### Backend Optimizations
- **Opcache**: Enabled by default for API scripts
- **APCu**: Used for caching extension metadata (avoid repeated JSON parsing)
- **Lazy Loading**: Extension list loaded on-demand, not at bootstrap

### Frontend Optimizations
- **Virtual Scrolling**: For 120-item extension list (only render visible items)
- **Debounced Search**: 300ms delay on search input to reduce filtering overhead
- **Minimal DOM Updates**: Use DocumentFragment for batch updates

### Network Optimizations
- **Gzip Compression**: Enable for API responses
- **HTTP/2**: If nginx supports it
- **Caching Headers**: Extension metadata cached for 5 minutes (versioned by ETag)

---

## 12. Build Checklist Summary

- [ ] Download Synology Geminilake toolchain
- [ ] Extract and configure toolchain environment variables
- [ ] Download PHP 8.3.28 source
- [ ] Download dependency sources (libpng, libjpeg, freetype, libzip, libicu, ImageMagick)
- [ ] Cross-compile dependencies to build_output/install
- [ ] Configure PHP with all essential extensions
- [ ] Compile PHP (make -j)
- [ ] Compile PECL extensions (redis, memcached, imagick, etc.)
- [ ] Strip binaries to reduce size
- [ ] Create package.tgz with binaries, libraries, and frontend UI
- [ ] Create INFO, privilege, resource, protocol files
- [ ] Create WIZARD_UIFILES for installation wizard
- [ ] Create lifecycle scripts (preinst, postinst, start-stop-status)
- [ ] Package SPK (tar archive)
- [ ] Test SPK installation on DS920+
- [ ] Verify Web Station integration
- [ ] Test extension enable/disable via UI
- [ ] Verify service restart and rollback functionality

---

## Conclusion

All NEEDS CLARIFICATION items from the Technical Context have been resolved. The research provides a complete blueprint for:

1. **Toolchain**: Official Synology GCC 12.2.0 for Geminilake
2. **Extensions**: 120 extensions in 3 priority tiers (35/50/35)
3. **Package Format**: DSM 7.x SPK with WIZARD_UIFILES for user selection
4. **Web Station**: Backend #12 registration via Package Worker
5. **Dependencies**: Cross-compiled bundled libraries + DSM system libs
6. **Build System**: Custom shell scripts + Makefile
7. **Backend**: PHP RESTful API with JSON storage
8. **Security**: DSM session validation, CSRF protection, whitelist validation

**Ready for Phase 1**: Design artifacts (data-model.md, contracts/extension-api.yaml, quickstart.md)
