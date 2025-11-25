#!/bin/bash
# Dependency Cross-Compilation Script for Synology Geminilake
# Task T010

set -e

# Load environment variables
source "$(dirname "$0")/.env"

# Configuration
BUILD_ROOT="$(pwd)/build_output"
DOWNLOAD_DIR="$(pwd)/downloads"
SRC_DIR="${BUILD_ROOT}/src"
INSTALL_DIR="${BUILD_ROOT}/install"

mkdir -p "${DOWNLOAD_DIR}" "${SRC_DIR}" "${INSTALL_DIR}"

echo "==> Building dependencies for Synology Geminilake"
echo "==> Install prefix: ${INSTALL_DIR}"

# Dependency versions
OPENSSL_VERSION="3.5.4"
ZLIB_VERSION="1.3.1"
LIBPNG_VERSION="1.6.43"
LIBJPEG_VERSION="3.0.1"
FREETYPE_VERSION="2.13.2"
LIBZIP_VERSION="1.10.1"
ICU_VERSION="74.2"
IMAGEMAGICK_VERSION="7.1.1-28"
ONIGURUMA_VERSION="6.9.9"

# Function to download and extract
download_extract() {
    local url=$1
    local tarball=$(basename "$url")
    local dir=$2

    if [ ! -f "${DOWNLOAD_DIR}/${tarball}" ]; then
        echo "Downloading ${tarball}..."
        wget -P "${DOWNLOAD_DIR}" "$url"
    fi

    if [ ! -d "${SRC_DIR}/${dir}" ]; then
        echo "Extracting ${tarball}..."
        tar xf "${DOWNLOAD_DIR}/${tarball}" -C "${SRC_DIR}"
    fi
}

# Build zlib (required by libpng and OpenSSL)
build_zlib() {
    echo "==> Building zlib ${ZLIB_VERSION}"
    download_extract "https://zlib.net/zlib-${ZLIB_VERSION}.tar.gz" "zlib-${ZLIB_VERSION}"

    cd "${SRC_DIR}/zlib-${ZLIB_VERSION}"
    CHOST=x86_64-pc-linux-gnu \
    ./configure \
        --prefix="${INSTALL_DIR}"
    make -j$(nproc)
    make install
}

# Build OpenSSL (required by libzip and PHP)
build_openssl() {
    echo "==> Building OpenSSL ${OPENSSL_VERSION}"
    download_extract "https://www.openssl.org/source/openssl-${OPENSSL_VERSION}.tar.gz" "openssl-${OPENSSL_VERSION}"

    cd "${SRC_DIR}/openssl-${OPENSSL_VERSION}"

    # Configure OpenSSL for x86-64
    # Note: We use CC environment variable instead of --cross-compile-prefix
    ./Configure linux-x86_64 \
        --prefix="${INSTALL_DIR}" \
        --openssldir="${INSTALL_DIR}/ssl" \
        zlib-dynamic \
        shared \
        no-tests \
        --libdir=lib

    make -j$(nproc)
    make install_sw install_ssldirs
}

# Build libpng
build_libpng() {
    echo "==> Building libpng ${LIBPNG_VERSION}"
    download_extract "https://downloads.sourceforge.net/libpng/libpng-${LIBPNG_VERSION}.tar.xz" "libpng-${LIBPNG_VERSION}"

    cd "${SRC_DIR}/libpng-${LIBPNG_VERSION}"
    ./configure \
        --host=x86_64-pc-linux-gnu \
        --prefix="${INSTALL_DIR}" \
        --enable-shared \
        --disable-static
    make -j$(nproc)
    make install
}

# Build libjpeg-turbo
build_libjpeg() {
    echo "==> Building libjpeg-turbo ${LIBJPEG_VERSION}"
    download_extract "https://downloads.sourceforge.net/libjpeg-turbo/libjpeg-turbo-${LIBJPEG_VERSION}.tar.gz" "libjpeg-turbo-${LIBJPEG_VERSION}"

    cd "${SRC_DIR}/libjpeg-turbo-${LIBJPEG_VERSION}"
    mkdir -p build && cd build
    cmake .. \
        -DCMAKE_SYSTEM_NAME=Linux \
        -DCMAKE_SYSTEM_PROCESSOR=x86_64 \
        -DCMAKE_C_COMPILER=${CC} \
        -DCMAKE_INSTALL_PREFIX="${INSTALL_DIR}" \
        -DCMAKE_C_FLAGS="${CFLAGS}" \
        -DCMAKE_EXE_LINKER_FLAGS="${LDFLAGS}" \
        -DCMAKE_SHARED_LINKER_FLAGS="${LDFLAGS}" \
        -DENABLE_SHARED=ON \
        -DENABLE_STATIC=OFF
    make -j$(nproc)
    make install
}

# Build freetype
build_freetype() {
    echo "==> Building freetype ${FREETYPE_VERSION}"
    download_extract "https://downloads.sourceforge.net/freetype/freetype-${FREETYPE_VERSION}.tar.xz" "freetype-${FREETYPE_VERSION}"

    cd "${SRC_DIR}/freetype-${FREETYPE_VERSION}"
    ./configure \
        --host=x86_64-pc-linux-gnu \
        --prefix="${INSTALL_DIR}" \
        --enable-shared \
        --disable-static \
        --with-png=yes
    make -j$(nproc)
    make install
}

# Build oniguruma (required by libzip)
build_oniguruma() {
    echo "==> Building oniguruma ${ONIGURUMA_VERSION}"
    download_extract "https://github.com/kkos/oniguruma/releases/download/v${ONIGURUMA_VERSION}/onig-${ONIGURUMA_VERSION}.tar.gz" "onig-${ONIGURUMA_VERSION}"

    cd "${SRC_DIR}/onig-${ONIGURUMA_VERSION}"
    ./configure \
        --host=x86_64-pc-linux-gnu \
        --prefix="${INSTALL_DIR}" \
        --enable-shared \
        --disable-static
    make -j$(nproc)
    make install
}

# Build libzip
build_libzip() {
    echo "==> Building libzip ${LIBZIP_VERSION}"
    download_extract "https://libzip.org/download/libzip-${LIBZIP_VERSION}.tar.xz" "libzip-${LIBZIP_VERSION}"

    cd "${SRC_DIR}/libzip-${LIBZIP_VERSION}"
    mkdir -p build && cd build
    cmake .. \
        -DCMAKE_SYSTEM_NAME=Linux \
        -DCMAKE_SYSTEM_PROCESSOR=x86_64 \
        -DCMAKE_C_COMPILER=${CC} \
        -DCMAKE_INSTALL_PREFIX="${INSTALL_DIR}" \
        -DCMAKE_C_FLAGS="${CFLAGS}" \
        -DCMAKE_EXE_LINKER_FLAGS="${LDFLAGS} -Wl,-rpath,${INSTALL_DIR}/lib" \
        -DCMAKE_SHARED_LINKER_FLAGS="${LDFLAGS} -Wl,-rpath,${INSTALL_DIR}/lib" \
        -DCMAKE_INSTALL_RPATH="${INSTALL_DIR}/lib" \
        -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON \
        -DBUILD_SHARED_LIBS=ON \
        -DBUILD_TOOLS=OFF \
        -DBUILD_REGRESS=OFF \
        -DBUILD_EXAMPLES=OFF \
        -DBUILD_DOC=OFF
    make -j$(nproc)
    make install
}

# Build ICU
build_icu() {
    echo "==> Building ICU ${ICU_VERSION}"
    local ICU_VERSION_UNDERSCORE=$(echo ${ICU_VERSION} | tr '.' '_')
    download_extract "https://github.com/unicode-org/icu/releases/download/release-${ICU_VERSION_UNDERSCORE}/icu4c-${ICU_VERSION_UNDERSCORE}-src.tgz" "icu"

    cd "${SRC_DIR}/icu/source"
    ./configure \
        --host=x86_64-pc-linux-gnu \
        --prefix="${INSTALL_DIR}" \
        --enable-shared \
        --disable-static
    make -j$(nproc)
    make install
}

# Build ImageMagick
build_imagemagick() {
    echo "==> Building ImageMagick ${IMAGEMAGICK_VERSION}"
    download_extract "https://github.com/ImageMagick/ImageMagick/archive/refs/tags/${IMAGEMAGICK_VERSION}.tar.gz" "ImageMagick-${IMAGEMAGICK_VERSION}"

    cd "${SRC_DIR}/ImageMagick-${IMAGEMAGICK_VERSION}"
    ./configure \
        --host=x86_64-pc-linux-gnu \
        --prefix="${INSTALL_DIR}" \
        --enable-shared \
        --disable-static \
        --with-png=yes \
        --with-jpeg=yes \
        --with-freetype=yes
    make -j$(nproc)
    make install
}

# Main build sequence
echo "==> Starting dependency builds"

build_oniguruma
build_zlib
build_openssl
build_libpng
build_libjpeg
build_freetype
build_libzip
build_icu
build_imagemagick

echo "==> All dependencies built successfully!"
echo "==> Libraries installed to: ${INSTALL_DIR}"
echo "==> You can now run configure-php.sh"
