# Makefile for Parallel Dependency Compilation
# Task T011
# Synology Geminilake Cross-Compilation

.PHONY: all clean deps php pecl package help

# Load environment from .env
include .env
export

# Directories
BUILD_ROOT := $(shell pwd)/build_output
DOWNLOAD_DIR := $(shell pwd)/downloads
SRC_DIR := $(BUILD_ROOT)/src
INSTALL_DIR := $(BUILD_ROOT)/install
PHP_VERSION := 8.3.28
PHP_SRC_DIR := $(DOWNLOAD_DIR)/php-$(PHP_VERSION)

# Dependency versions
LIBPNG_VERSION := 1.6.43
LIBJPEG_VERSION := 3.0.1
FREETYPE_VERSION := 2.13.2
LIBZIP_VERSION := 1.10.1
ICU_VERSION := 74.2
IMAGEMAGICK_VERSION := 7.1.1-28
ONIGURUMA_VERSION := 6.9.9

# Dependency targets
DEPS := oniguruma libpng libjpeg freetype libzip icu imagemagick

all: deps php pecl package

help:
	@echo "Available targets:"
	@echo "  all          - Build everything (deps, php, pecl, package)"
	@echo "  deps         - Build all dependencies in parallel"
	@echo "  php          - Configure and build PHP"
	@echo "  pecl         - Build PECL extensions"
	@echo "  package      - Create SPK package"
	@echo "  clean        - Remove build artifacts"
	@echo "  clean-all    - Remove downloads and build artifacts"

# Create directories
$(BUILD_ROOT) $(DOWNLOAD_DIR) $(SRC_DIR) $(INSTALL_DIR):
	mkdir -p $@

# Dependency: oniguruma
oniguruma: $(INSTALL_DIR)
	@echo "==> Building oniguruma $(ONIGURUMA_VERSION)"
	@if [ ! -f $(INSTALL_DIR)/lib/libonig.so ]; then \
		mkdir -p $(SRC_DIR); \
		cd $(DOWNLOAD_DIR) && \
		[ -f onig-$(ONIGURUMA_VERSION).tar.gz ] || \
		wget https://github.com/kkos/oniguruma/releases/download/v$(ONIGURUMA_VERSION)/onig-$(ONIGURUMA_VERSION).tar.gz && \
		cd $(SRC_DIR) && \
		tar xf $(DOWNLOAD_DIR)/onig-$(ONIGURUMA_VERSION).tar.gz && \
		cd onig-$(ONIGURUMA_VERSION) && \
		./configure --host=x86_64-pc-linux-gnu --prefix=$(INSTALL_DIR) --enable-shared --disable-static && \
		make -j$$(nproc) && \
		make install; \
	fi

# Dependency: libpng
libpng: $(INSTALL_DIR)
	@echo "==> Building libpng $(LIBPNG_VERSION)"
	@if [ ! -f $(INSTALL_DIR)/lib/libpng16.so ]; then \
		mkdir -p $(SRC_DIR); \
		cd $(DOWNLOAD_DIR) && \
		[ -f libpng-$(LIBPNG_VERSION).tar.xz ] || \
		wget https://downloads.sourceforge.net/libpng/libpng-$(LIBPNG_VERSION).tar.xz && \
		cd $(SRC_DIR) && \
		tar xf $(DOWNLOAD_DIR)/libpng-$(LIBPNG_VERSION).tar.xz && \
		cd libpng-$(LIBPNG_VERSION) && \
		./configure --host=x86_64-pc-linux-gnu --prefix=$(INSTALL_DIR) --enable-shared --disable-static && \
		make -j$$(nproc) && \
		make install; \
	fi

# Dependency: libjpeg-turbo
libjpeg: $(INSTALL_DIR)
	@echo "==> Building libjpeg-turbo $(LIBJPEG_VERSION)"
	@if [ ! -f $(INSTALL_DIR)/lib/libjpeg.so ]; then \
		mkdir -p $(SRC_DIR); \
		cd $(DOWNLOAD_DIR) && \
		[ -f libjpeg-turbo-$(LIBJPEG_VERSION).tar.gz ] || \
		wget https://downloads.sourceforge.net/libjpeg-turbo/libjpeg-turbo-$(LIBJPEG_VERSION).tar.gz && \
		cd $(SRC_DIR) && \
		tar xf $(DOWNLOAD_DIR)/libjpeg-turbo-$(LIBJPEG_VERSION).tar.gz && \
		cd libjpeg-turbo-$(LIBJPEG_VERSION) && \
		mkdir -p build && cd build && \
		cmake .. -DCMAKE_SYSTEM_NAME=Linux -DCMAKE_C_COMPILER=$(CC) -DCMAKE_INSTALL_PREFIX=$(INSTALL_DIR) -DENABLE_SHARED=ON -DENABLE_STATIC=OFF && \
		make -j$$(nproc) && \
		make install; \
	fi

# Dependency: freetype
freetype: $(INSTALL_DIR) libpng
	@echo "==> Building freetype $(FREETYPE_VERSION)"
	@if [ ! -f $(INSTALL_DIR)/lib/libfreetype.so ]; then \
		mkdir -p $(SRC_DIR); \
		cd $(DOWNLOAD_DIR) && \
		[ -f freetype-$(FREETYPE_VERSION).tar.xz ] || \
		wget https://downloads.sourceforge.net/freetype/freetype-$(FREETYPE_VERSION).tar.xz && \
		cd $(SRC_DIR) && \
		tar xf $(DOWNLOAD_DIR)/freetype-$(FREETYPE_VERSION).tar.xz && \
		cd freetype-$(FREETYPE_VERSION) && \
		./configure --host=x86_64-pc-linux-gnu --prefix=$(INSTALL_DIR) --enable-shared --disable-static --with-png=yes && \
		make -j$$(nproc) && \
		make install; \
	fi

# Dependency: libzip
libzip: $(INSTALL_DIR)
	@echo "==> Building libzip $(LIBZIP_VERSION)"
	@if [ ! -f $(INSTALL_DIR)/lib/libzip.so ]; then \
		mkdir -p $(SRC_DIR); \
		cd $(DOWNLOAD_DIR) && \
		[ -f libzip-$(LIBZIP_VERSION).tar.xz ] || \
		wget https://libzip.org/download/libzip-$(LIBZIP_VERSION).tar.xz && \
		cd $(SRC_DIR) && \
		tar xf $(DOWNLOAD_DIR)/libzip-$(LIBZIP_VERSION).tar.xz && \
		cd libzip-$(LIBZIP_VERSION) && \
		mkdir -p build && cd build && \
		cmake .. -DCMAKE_SYSTEM_NAME=Linux -DCMAKE_C_COMPILER=$(CC) -DCMAKE_INSTALL_PREFIX=$(INSTALL_DIR) -DBUILD_SHARED_LIBS=ON && \
		make -j$$(nproc) && \
		make install; \
	fi

# Dependency: ICU
icu: $(INSTALL_DIR)
	@echo "==> Building ICU $(ICU_VERSION)"
	@if [ ! -f $(INSTALL_DIR)/lib/libicuuc.so ]; then \
		mkdir -p $(SRC_DIR); \
		ICU_VERSION_UNDERSCORE=$$(echo $(ICU_VERSION) | tr '.' '_'); \
		cd $(DOWNLOAD_DIR) && \
		[ -f icu4c-$${ICU_VERSION_UNDERSCORE}-src.tgz ] || \
		wget https://github.com/unicode-org/icu/releases/download/release-$${ICU_VERSION_UNDERSCORE}/icu4c-$${ICU_VERSION_UNDERSCORE}-src.tgz && \
		cd $(SRC_DIR) && \
		tar xf $(DOWNLOAD_DIR)/icu4c-$${ICU_VERSION_UNDERSCORE}-src.tgz && \
		cd icu/source && \
		./configure --host=x86_64-pc-linux-gnu --prefix=$(INSTALL_DIR) --enable-shared --disable-static && \
		make -j$$(nproc) && \
		make install; \
	fi

# Dependency: ImageMagick
imagemagick: $(INSTALL_DIR) libpng libjpeg freetype
	@echo "==> Building ImageMagick $(IMAGEMAGICK_VERSION)"
	@if [ ! -f $(INSTALL_DIR)/lib/libMagickCore*.so ]; then \
		mkdir -p $(SRC_DIR); \
		cd $(DOWNLOAD_DIR) && \
		[ -f ImageMagick-$(IMAGEMAGICK_VERSION).tar.gz ] || \
		wget https://github.com/ImageMagick/ImageMagick/archive/refs/tags/$(IMAGEMAGICK_VERSION).tar.gz -O ImageMagick-$(IMAGEMAGICK_VERSION).tar.gz && \
		cd $(SRC_DIR) && \
		tar xf $(DOWNLOAD_DIR)/ImageMagick-$(IMAGEMAGICK_VERSION).tar.gz && \
		cd ImageMagick-$(IMAGEMAGICK_VERSION) && \
		./configure --host=x86_64-pc-linux-gnu --prefix=$(INSTALL_DIR) --enable-shared --disable-static --with-png=yes --with-jpeg=yes --with-freetype=yes && \
		make -j$$(nproc) && \
		make install; \
	fi

# Build all dependencies
deps: $(DEPS)
	@echo "==> All dependencies built successfully"

# Configure and build PHP
php: deps
	@echo "==> Building PHP $(PHP_VERSION)"
	@./configure-php.sh
	@cd $(PHP_SRC_DIR) && make -j$$(nproc)
	@cd $(PHP_SRC_DIR) && make INSTALL_ROOT=$(BUILD_ROOT)/staging install
	@echo "==> PHP built successfully"

# Build PECL extensions
pecl: php
	@echo "==> Building PECL extensions"
	@./build-pecl.sh

# Create SPK package
package: php pecl
	@echo "==> Creating SPK package"
	@./package-spk.sh

# Clean build artifacts
clean:
	rm -rf $(BUILD_ROOT)
	rm -rf $(PHP_SRC_DIR)/Makefile

# Clean everything including downloads
clean-all: clean
	rm -rf $(DOWNLOAD_DIR)
	@echo "==> All cleaned"

# Print variables for debugging
debug:
	@echo "BUILD_ROOT: $(BUILD_ROOT)"
	@echo "DOWNLOAD_DIR: $(DOWNLOAD_DIR)"
	@echo "SRC_DIR: $(SRC_DIR)"
	@echo "INSTALL_DIR: $(INSTALL_DIR)"
	@echo "CC: $(CC)"
	@echo "CFLAGS: $(CFLAGS)"
	@echo "LDFLAGS: $(LDFLAGS)"
