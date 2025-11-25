#!/bin/bash
# PHP 8.3.28 Configuration Script - ALL EXTENSIONS AS SHARED
# Cross-compilation for Synology Geminilake (DSM 7.x)

set -e

BUILD_ROOT=/home/claude/php8.3-synology-build/build
TOOLCHAIN="$BUILD_ROOT/x86_64-pc-linux-gnu"
INSTALL_PREFIX="$BUILD_ROOT/build_output/install_shared"
PHP_SOURCE="$BUILD_ROOT/downloads/php-8.3.28"
DEP_PREFIX="$BUILD_ROOT/build_output/install"

# Cross-compilation environment
export CC="$TOOLCHAIN/bin/x86_64-pc-linux-gnu-gcc"
export CXX="$TOOLCHAIN/bin/x86_64-pc-linux-gnu-g++"
export AR="$TOOLCHAIN/bin/x86_64-pc-linux-gnu-ar"
export RANLIB="$TOOLCHAIN/bin/x86_64-pc-linux-gnu-ranlib"
export STRIP="$TOOLCHAIN/bin/x86_64-pc-linux-gnu-strip"

export CFLAGS="-O2 -I$DEP_PREFIX/include"
export CPPFLAGS="-I$DEP_PREFIX/include"
export CXXFLAGS="-O2 -I$DEP_PREFIX/include"
export LDFLAGS="-L$DEP_PREFIX/lib -Wl,-rpath,/var/packages/PHP8328/target/lib -Wl,-rpath,$DEP_PREFIX/lib"
export PKG_CONFIG_PATH="$DEP_PREFIX/lib/pkgconfig"
export LD_LIBRARY_PATH="$DEP_PREFIX/lib"
export LIBRARY_PATH="$DEP_PREFIX/lib"

# For cross-compilation ac_cv hints
export ac_cv_func_BZ2_bzerror=yes

# Extra libs for cross-compilation linkage
export LIBS="-lssl -lcrypto -lz -lm -lrt"

echo "=== PHP 8.3.28 Configuration - ALL EXTENSIONS AS SHARED ==="
echo "Install prefix: $INSTALL_PREFIX"
echo "Dependencies: $DEP_PREFIX"
echo ""

# Clean previous shared build
rm -rf "$INSTALL_PREFIX"
mkdir -p "$INSTALL_PREFIX"

cd "$PHP_SOURCE"

# Clean previous build
make distclean 2>/dev/null || true

# Configure PHP with ALL extensions as SHARED
# Core extensions that CANNOT be shared: Core, date, pcre, Reflection, SPL, standard, hash, random, json, libxml
# All others will be compiled as shared (.so files)

./configure \
    --host=x86_64-pc-linux-gnu \
    --prefix="$INSTALL_PREFIX" \
    --with-config-file-path="/var/packages/PHP8328/target/etc" \
    --with-config-file-scan-dir="/var/packages/PHP8328/target/etc/conf.d" \
    --disable-debug \
    --disable-rpath \
    --enable-fpm \
    --with-fpm-user=http \
    --with-fpm-group=http \
    --with-libxml \
    --with-pic \
    --with-mhash \
    \
    --enable-bcmath=shared \
    --enable-calendar=shared \
    --enable-ctype=shared \
    --enable-dom=shared \
    --enable-exif=shared \
    --enable-fileinfo=shared \
    --enable-filter=shared \
    --enable-ftp=shared \
    --enable-intl=shared \
    --enable-mbstring=shared \
    --enable-opcache=shared \
    --enable-pcntl=shared \
    --enable-pdo=shared \
    --enable-phar=shared \
    --enable-posix=shared \
    --enable-session=shared \
    --enable-shmop=shared \
    --enable-simplexml=shared \
    --enable-soap=shared \
    --enable-sockets=shared \
    --enable-sysvmsg=shared \
    --enable-sysvsem=shared \
    --enable-sysvshm=shared \
    --enable-tokenizer=shared \
    --enable-xml=shared \
    --enable-xmlreader=shared \
    --enable-xmlwriter=shared \
    \
    --with-bz2=shared,"$DEP_PREFIX" \
    --with-curl=shared,"$DEP_PREFIX" \
    --enable-gd=shared \
    --with-jpeg="$DEP_PREFIX" \
    --with-freetype="$DEP_PREFIX" \
    --with-gettext=shared,"$DEP_PREFIX" \
    --with-iconv=shared \
    --with-mysqli=shared,mysqlnd \
    --with-openssl=shared,"$DEP_PREFIX" \
    --with-pdo-mysql=shared,mysqlnd \
    --with-pdo-sqlite=shared,"$DEP_PREFIX" \
    --without-readline \
    --with-sodium=shared,"$DEP_PREFIX" \
    --with-sqlite3=shared,"$DEP_PREFIX" \
    --with-zip=shared,"$DEP_PREFIX" \
    --with-zlib=shared,"$DEP_PREFIX" \
    --without-password-argon2

echo ""
echo "=== Configuration complete ==="
echo "Run 'make -j\$(nproc)' to compile"
echo "Run 'make install' to install"
