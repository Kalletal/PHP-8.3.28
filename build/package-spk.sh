#!/bin/bash
# SPK Package Creation Script for PHP 8.3.28
# Task T013

set -e

# Configuration
PHP_VERSION="8.3.28"
PACKAGE_VERSION="0001"
PACKAGE_NAME="PHP8328"
BUILD_ROOT="$(pwd)/build_output"
STAGING_DIR="${BUILD_ROOT}/staging"
PACKAGE_DIR="$(pwd)/../package"
OUTPUT_DIR="$(pwd)/output"

echo "==> Creating SPK package: ${PACKAGE_NAME}-${PHP_VERSION}-${PACKAGE_VERSION}"

# Verify staging directory exists
if [ ! -d "${STAGING_DIR}" ]; then
    echo "ERROR: Staging directory not found. Build PHP first."
    exit 1
fi

# Create output directory
mkdir -p "${OUTPUT_DIR}"

# Prepare package directory
cd "${PACKAGE_DIR}"

# Clean previous builds
rm -rf target package.tgz

# Create target directory structure
mkdir -p target/{bin,lib/php/extensions,etc/conf.d,ui,api,var/logs}

echo "==> Copying PHP binaries"
cp "${STAGING_DIR}/usr/local/bin/php" target/bin/
cp "${STAGING_DIR}/usr/local/bin/php-fpm" target/bin/
cp "${STAGING_DIR}/usr/local/bin/phpize" target/bin/
cp "${STAGING_DIR}/usr/local/bin/php-config" target/bin/

echo "==> Copying PHP extensions"
EXT_DIR=$(find "${STAGING_DIR}/usr/local/lib/php/extensions" -type d -name "no-debug-*" | head -n1)
if [ -d "${EXT_DIR}" ]; then
    cp "${EXT_DIR}"/*.so target/lib/php/extensions/
else
    echo "WARNING: No extensions directory found"
fi

echo "==> Copying PHP configuration files"
cp "${STAGING_DIR}/usr/local/lib/php.ini" target/etc/php.ini 2>/dev/null || echo "# PHP Configuration" > target/etc/php.ini

echo "==> Copying frontend UI"
cp -r ../frontend/src/* target/ui/

echo "==> Copying backend API"
mkdir -p target/api/src
cp -r ../backend/src/* target/api/src/
cp -r ../backend/vendor target/api/ 2>/dev/null || echo "WARNING: Composer vendor not found, run 'composer install' in backend/"

echo "==> Copying default configuration files"
cp conf/php-fpm.conf target/etc/
cp conf/extensions.json target/etc/
cp conf/config.json target/etc/

echo "==> Stripping binaries"
strip --strip-unneeded target/bin/* 2>/dev/null || true
strip --strip-unneeded target/lib/php/extensions/*.so 2>/dev/null || true

echo "==> Setting permissions"
chmod +x target/bin/*
chmod 644 target/lib/php/extensions/*.so
chmod 755 target/api/src/api/*.php

echo "==> Creating package.tgz"
cd target
tar czf ../package.tgz *
cd ..

echo "==> Calculating checksums"
# Calculate MD5 for INFO file
PACKAGE_SIZE=$(stat -c%s package.tgz 2>/dev/null || stat -f%z package.tgz)
PACKAGE_MD5=$(md5sum package.tgz | awk '{print $1}')

# Update INFO file with actual values
sed -i.bak "s/^version=.*/version=\"${PHP_VERSION}-${PACKAGE_VERSION}\"/" INFO
sed -i.bak "s/^package_size=.*/package_size=\"${PACKAGE_SIZE}\"/" INFO
sed -i.bak "s/^checksum=.*/checksum=\"${PACKAGE_MD5}\"/" INFO
rm -f INFO.bak

echo "==> Creating SPK archive"
tar cf "${OUTPUT_DIR}/${PACKAGE_NAME}-${PHP_VERSION}-${PACKAGE_VERSION}.spk" \
    INFO \
    PACKAGE_ICON.PNG \
    PACKAGE_ICON_256.PNG \
    LICENSE \
    scripts \
    conf \
    WIZARD_UIFILES \
    package.tgz

echo "==> SPK package created successfully!"
echo "==> Package location: ${OUTPUT_DIR}/${PACKAGE_NAME}-${PHP_VERSION}-${PACKAGE_VERSION}.spk"
echo "==> Package size: $(du -h "${OUTPUT_DIR}/${PACKAGE_NAME}-${PHP_VERSION}-${PACKAGE_VERSION}.spk" | cut -f1)"

# Generate installation instructions
cat > "${OUTPUT_DIR}/INSTALL.txt" << EOF
PHP 8.3.28 Extension Manager - Installation Instructions
========================================================

Package: ${PACKAGE_NAME}-${PHP_VERSION}-${PACKAGE_VERSION}.spk
Build Date: $(date)

Installation Steps:
-------------------

1. Upload SPK to Synology NAS:
   scp ${PACKAGE_NAME}-${PHP_VERSION}-${PACKAGE_VERSION}.spk admin@your-nas-ip:/tmp/

2. Install via Package Center:
   - Open DSM Package Center
   - Click "Manual Install"
   - Select the uploaded SPK file
   - Follow installation wizard
   - Select desired PHP extensions
   - Complete installation

3. Verify Installation:
   ssh admin@your-nas-ip
   /var/packages/${PACKAGE_NAME}/target/bin/php -v
   /var/packages/${PACKAGE_NAME}/target/bin/php -m

4. Web Station Integration:
   - Open Web Station
   - Create new PHP Backend (or edit existing)
   - Select "PHP 8.3" from dropdown
   - Configure virtual hosts

5. Extension Management:
   - Open Package Center
   - Find "${PACKAGE_NAME}" package
   - Click "Open" button
   - Enable/disable extensions as needed

Troubleshooting:
---------------

- Check logs: /var/packages/${PACKAGE_NAME}/var/logs/
- PHP-FPM status: ps aux | grep php-fpm | grep php83
- Extension list: /var/packages/${PACKAGE_NAME}/target/bin/php -m
- Service restart: /var/packages/${PACKAGE_NAME}/scripts/start-stop-status restart

For more information, see documentation in the package.
EOF

echo "==> Installation instructions: ${OUTPUT_DIR}/INSTALL.txt"
echo "==> Build complete!"
