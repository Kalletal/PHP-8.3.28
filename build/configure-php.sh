#!/bin/bash
# PHP 8.3.28 Cross-Compilation Configuration Script for Synology Geminilake
# Task T009

set -e

# Load environment variables
source "$(dirname "$0")/.env"

# Configuration
PHP_VERSION="8.3.28"
PHP_SOURCE_DIR="$(pwd)/downloads/php-${PHP_VERSION}"
BUILD_ROOT="$(pwd)/build_output"
INSTALL_PREFIX="/var/packages/PHP8328/target"

echo "==> Configuring PHP ${PHP_VERSION} for Synology Geminilake"

cd "${PHP_SOURCE_DIR}"

# Run buildconf if needed
if [ ! -f "./configure" ]; then
    echo "Running buildconf..."
    ./buildconf --force
fi

# Configure PHP with essential extensions
./configure \
    --host=x86_64-pc-linux-gnu \
    --target=x86_64-pc-linux-gnu \
    --build=x86_64-linux-gnu \
    --prefix=/usr/local \
    --sysconfdir=/etc \
    --localstatedir=/var \
    --with-config-file-path=${INSTALL_PREFIX}/etc \
    --with-config-file-scan-dir=${INSTALL_PREFIX}/etc/conf.d \
    \
    --enable-fpm \
    --with-fpm-user=http \
    --with-fpm-group=http \
    \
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
    --enable-shmop \
    --enable-soap \
    --enable-sockets \
    --enable-sysvmsg \
    --enable-sysvsem \
    --enable-sysvshm \
    --with-bz2 \
    --with-curl \
    --with-gettext \
    --with-iconv \
    --with-mysqli \
    --with-openssl \
    --with-pdo-mysql \
    --with-pdo-pgsql \
    --with-pgsql \
    --with-pdo-sqlite \
    --with-sqlite3 \
    --with-readline \
    --with-sodium \
    --with-xmlrpc \
    --with-xsl \
    --with-zip \
    --with-zlib \
    \
    --disable-debug \
    --disable-rpath \
    \
    --with-libxml-dir=${BUILD_ROOT}/install \
    --with-libdir=lib \
    PKG_CONFIG_PATH="${BUILD_ROOT}/install/lib/pkgconfig:${SYSROOT}/usr/lib/pkgconfig"

echo "==> Configuration complete!"
echo "==> Next: Run 'make -j\$(nproc)' to compile PHP"
