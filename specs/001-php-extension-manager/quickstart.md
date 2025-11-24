# Quick Start Guide: PHP 8.3.28 Extension Manager Development

**Feature**: 001-php-extension-manager
**Date**: 2025-11-24

## Prerequisites

- **Build Machine**: Linux VM at gilles@10.64.0.251 (SSH access)
- **Target Hardware**: Synology DS920+ (Geminilake architecture, DSM 7.2.2)
- **Git**: Repository cloned locally
- **Disk Space**: ~10GB for toolchain, sources, and build outputs

## Environment Setup

### 1. Connect to Build VM

```bash
ssh gilles@10.64.0.251
cd ~/php8.3-synology-build
git clone <repository-url> .
```

### 2. Download Synology Toolchain

```bash
cd build
wget https://archive.synology.com/download/ToolChain/toolchain/7.2-63134/geminilake-gcc1220_glibc236_x86_64-GPL.txz
md5sum geminilake-gcc1220_glibc236_x86_64-GPL.txz
# Should output: 51f2a077e413974454db93e799e90388

sudo tar xJf geminilake-gcc1220_glibc236_x86_64-GPL.txz -C /usr/local/
```

### 3. Download PHP 8.3.28 Source

```bash
wget https://www.php.net/distributions/php-8.3.28.tar.xz
tar xf php-8.3.28.tar.xz
```

### 4. Set Environment Variables

```bash
export TOOLCHAIN_ROOT=/usr/local/x86_64-pc-linux-gnu
export SYSROOT=${TOOLCHAIN_ROOT}/x86_64-pc-linux-gnu/sysroot
export CC=${TOOLCHAIN_ROOT}/bin/x86_64-pc-linux-gnu-gcc
export CXX=${TOOLCHAIN_ROOT}/bin/x86_64-pc-linux-gnu-g++
export LD=${TOOLCHAIN_ROOT}/bin/x86_64-pc-linux-gnu-ld
export AR=${TOOLCHAIN_ROOT}/bin/x86_64-pc-linux-gnu-ar
export RANLIB=${TOOLCHAIN_ROOT}/bin/x86_64-pc-linux-gnu-ranlib
export STRIP=${TOOLCHAIN_ROOT}/bin/x86_64-pc-linux-gnu-strip
export CFLAGS="-O2 -I${SYSROOT}/usr/include"
export LDFLAGS="-L${SYSROOT}/usr/lib"
export PATH="${TOOLCHAIN_ROOT}/bin:$PATH"
```

## Building PHP 8.3.28

### 1. Configure PHP

```bash
cd php-8.3.28
./buildconf --force

./configure \
    --host=x86_64-pc-linux-gnu \
    --target=x86_64-pc-linux-gnu \
    --build=x86_64-linux-gnu \
    --prefix=/usr/local \
    --with-config-file-path=/var/packages/PHP8328/target/etc \
    --with-config-file-scan-dir=/var/packages/PHP8328/target/etc/conf.d \
    --enable-fpm \
    --with-fpm-user=http \
    --with-fpm-group=http \
    --enable-cli \
    --enable-mbstring \
    --enable-opcache \
    --with-openssl \
    --with-curl \
    --enable-gd \
    --with-mysqli \
    --with-pdo-mysql \
    --with-zip \
    --enable-bcmath \
    --enable-sockets \
    --disable-debug
```

### 2. Build PHP

```bash
make -j$(nproc)
# This takes 10-20 minutes

# Install to staging directory
make INSTALL_ROOT=$(pwd)/../build_output/staging install
```

### 3. Strip Binaries

```bash
cd ../build_output/staging
find . -type f -executable -exec ${STRIP} --strip-unneeded {} \; 2>/dev/null || true
```

## Developing the Backend

### 1. Install Dependencies

```bash
cd backend
composer install
```

### 2. Run Tests

```bash
./vendor/bin/phpunit tests/
```

### 3. Local Development Server

```bash
cd backend/public
php -S localhost:8080
```

Access API at: http://localhost:8080/api/extensions

## Developing the Frontend

### 1. Serve Frontend Locally

```bash
cd frontend/src
python3 -m http.server 8000
```

Access UI at: http://localhost:8000

### 2. Configure API Endpoint

Edit `frontend/src/js/api-client.js`:

```javascript
const API_BASE_URL = 'http://localhost:8080/api';
```

## Building the SPK Package

### 1. Prepare Package Structure

```bash
cd package
mkdir -p target/{bin,lib/php/extensions,etc/conf.d,ui}

# Copy PHP binaries
cp ../build_output/staging/usr/local/bin/php target/bin/
cp ../build_output/staging/usr/local/bin/php-fpm target/bin/

# Copy extensions
cp ../build_output/staging/usr/local/lib/php/extensions/*.so target/lib/php/extensions/

# Copy frontend UI
cp -r ../frontend/src/* target/ui/

# Copy backend API
cp -r ../backend/src target/api
cp -r ../backend/vendor target/api/
```

### 2. Create package.tgz

```bash
cd target
tar czf ../package.tgz *
cd ..
```

### 3. Create SPK

```bash
tar cf PHP8328-8.3.28-0001.spk \
    INFO \
    PACKAGE_ICON.PNG \
    PACKAGE_ICON_256.PNG \
    LICENSE \
    scripts \
    conf \
    WIZARD_UIFILES \
    package.tgz
```

## Testing on Synology NAS

### 1. Upload SPK

```bash
scp PHP8328-8.3.28-0001.spk admin@10.64.0.251:/tmp/
```

### 2. Install via Package Center

1. Open DSM Package Center
2. Click Manual Install
3. Select `/tmp/PHP8328-8.3.28-0001.spk`
4. Follow installation wizard
5. Select extensions to install

### 3. Verify Installation

```bash
ssh admin@your-nas-ip
/var/packages/PHP8328/target/bin/php -v
# Should output: PHP 8.3.28 (cli)

/var/packages/PHP8328/target/bin/php -m
# Should list enabled extensions
```

### 4. Test Web Station Integration

1. Open Web Station
2. Create test virtual host
3. Select "PHP 8.3" from dropdown
4. Create `info.php`: `<?php phpinfo(); ?>`
5. Access via browser, verify PHP 8.3.28

### 5. Test Extension Manager UI

1. Open Package Center
2. Locate "PHP 8.3.28" package
3. Click "Open" button
4. UI should open showing extension list
5. Test enable/disable extensions
6. Verify service restarts successfully

## Common Issues & Solutions

### Issue: Toolchain not found
**Solution**: Verify toolchain extracted to `/usr/local/x86_64-pc-linux-gnu/`

### Issue: PHP configure fails
**Solution**: Check for missing dependencies, install development libraries

### Issue: Extension missing .so file
**Solution**: Compile extension separately with phpize

### Issue: Service fails to start on NAS
**Solution**: Check permissions, verify socket path, review error logs at `/var/packages/PHP8328/var/logs/`

### Issue: Web Station doesn't show PHP 8.3
**Solution**: Restart Web Station package, check `/usr/syno/etc/packages/WebStation/backend.d/php83.json` exists

## Development Workflow

1. Make changes to backend or frontend code
2. Run unit tests locally: `composer test`
3. Build SPK: `./build/package-spk.sh`
4. Deploy to test NAS
5. Verify functionality
6. Commit changes to Git

## Useful Commands

```bash
# Check PHP-FPM status on NAS
ps aux | grep php-fpm | grep php83

# View PHP error log
tail -f /var/packages/PHP8328/var/logs/php_errors.log

# List loaded extensions
/var/packages/PHP8328/target/bin/php -m

# Check shared library dependencies
ldd /var/packages/PHP8328/target/lib/php/extensions/redis.so

# Restart PHP-FPM manually
/var/packages/PHP8328/scripts/start-stop-status restart

# View modification logs
cat /var/packages/PHP8328/var/modifications.log | tail -n 20
```

## Documentation References

- [PHP Manual](https://www.php.net/manual/en/)
- [Synology Developer Guide](https://help.synology.com/developer-guide/)
- [Research Document](./research.md) - Detailed technical decisions
- [Data Model](./data-model.md) - Entity definitions
- [API Contract](./contracts/extension-api.yaml) - OpenAPI specification

## Support

For issues or questions:
1. Check `docs/TROUBLESHOOTING.md`
2. Review `research.md` for technical background
3. Check Synology developer forums
4. Review project Issues on GitHub
