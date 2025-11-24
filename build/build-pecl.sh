#!/bin/bash
# PECL Extensions Cross-Compilation Script for Synology Geminilake
# Task T012

set -e

# Load environment variables
source "$(dirname "$0")/.env"

# Configuration
PHP_VERSION="8.3.28"
PHP_SOURCE_DIR="$(pwd)/downloads/php-${PHP_VERSION}"
BUILD_ROOT="$(pwd)/build_output"
INSTALL_DIR="${BUILD_ROOT}/install"
STAGING_DIR="${BUILD_ROOT}/staging"
PHPIZE="${STAGING_DIR}/usr/local/bin/phpize"
PHP_CONFIG="${STAGING_DIR}/usr/local/bin/php-config"

echo "==> Building PECL extensions for PHP ${PHP_VERSION}"

# Ensure PHP is built
if [ ! -f "${PHPIZE}" ]; then
    echo "ERROR: PHP must be built first. Run 'make php' or './configure-php.sh && make'"
    exit 1
fi

# PECL extension versions
REDIS_VERSION="6.0.2"
MEMCACHED_VERSION="3.2.0"
IMAGICK_VERSION="3.7.0"
XDEBUG_VERSION="3.3.1"
APCU_VERSION="5.1.23"
MONGODB_VERSION="1.17.2"

DOWNLOAD_DIR="$(pwd)/downloads/pecl"
mkdir -p "${DOWNLOAD_DIR}"

# Function to build PECL extension
build_pecl_extension() {
    local name=$1
    local version=$2
    local url=$3
    local configure_args=$4

    echo "==> Building ${name} ${version}"

    local tarball="${name}-${version}.tgz"
    local src_dir="${DOWNLOAD_DIR}/${name}-${version}"

    # Download if not exists
    if [ ! -f "${DOWNLOAD_DIR}/${tarball}" ]; then
        echo "Downloading ${name}..."
        wget -P "${DOWNLOAD_DIR}" "${url}"
    fi

    # Extract
    if [ ! -d "${src_dir}" ]; then
        echo "Extracting ${name}..."
        tar xf "${DOWNLOAD_DIR}/${tarball}" -C "${DOWNLOAD_DIR}"
    fi

    # Build
    cd "${src_dir}"

    # Clean previous builds
    [ -f Makefile ] && make clean || true

    # Prepare extension
    ${PHPIZE}

    # Configure
    ./configure \
        --host=x86_64-pc-linux-gnu \
        --with-php-config=${PHP_CONFIG} \
        ${configure_args}

    # Compile
    make -j$(nproc)

    # Install to staging
    make INSTALL_ROOT="${STAGING_DIR}" install

    echo "==> ${name} built successfully"
}

# Build Redis extension
build_pecl_extension \
    "redis" \
    "${REDIS_VERSION}" \
    "https://pecl.php.net/get/redis-${REDIS_VERSION}.tgz" \
    "--enable-redis"

# Build Memcached extension
build_pecl_extension \
    "memcached" \
    "${MEMCACHED_VERSION}" \
    "https://pecl.php.net/get/memcached-${MEMCACHED_VERSION}.tgz" \
    "--enable-memcached --with-libmemcached-dir=${SYSROOT}/usr"

# Build Imagick extension
build_pecl_extension \
    "imagick" \
    "${IMAGICK_VERSION}" \
    "https://pecl.php.net/get/imagick-${IMAGICK_VERSION}.tgz" \
    "--with-imagick=${INSTALL_DIR}"

# Build Xdebug extension
build_pecl_extension \
    "xdebug" \
    "${XDEBUG_VERSION}" \
    "https://pecl.php.net/get/xdebug-${XDEBUG_VERSION}.tgz" \
    "--enable-xdebug"

# Build APCu extension
build_pecl_extension \
    "apcu" \
    "${APCU_VERSION}" \
    "https://pecl.php.net/get/apcu-${APCU_VERSION}.tgz" \
    "--enable-apcu"

# Build MongoDB extension
build_pecl_extension \
    "mongodb" \
    "${MONGODB_VERSION}" \
    "https://pecl.php.net/get/mongodb-${MONGODB_VERSION}.tgz" \
    "--enable-mongodb"

echo "==> All PECL extensions built successfully!"
echo "==> Extensions installed to: ${STAGING_DIR}/usr/local/lib/php/extensions/"
echo "==> Extension .so files:"
ls -lh "${STAGING_DIR}"/usr/local/lib/php/extensions/*/

# Strip debug symbols
echo "==> Stripping debug symbols from extensions"
find "${STAGING_DIR}/usr/local/lib/php/extensions" -name "*.so" -exec ${STRIP} --strip-unneeded {} \;

echo "==> PECL extension build complete!"
