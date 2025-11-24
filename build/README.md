# Build Scripts for PHP 8.3.28 on Synology Geminilake

This directory contains all build scripts for cross-compiling PHP 8.3.28 and its dependencies for Synology DS920+ (Geminilake architecture, DSM 7.2.2).

## Prerequisites

- **Build Machine**: Linux VM with SSH access (gilles@10.64.0.251)
- **Toolchain**: Synology Geminilake GCC 12.2.0, glibc 2.36
- **Disk Space**: ~10GB for toolchain, sources, and build outputs
- **Tools**: wget, tar, make, cmake, git

## Quick Start

### 1. Setup Toolchain

```bash
# Download and extract Synology toolchain
wget https://archive.synology.com/download/ToolChain/toolchain/7.2-63134/geminilake-gcc1220_glibc236_x86_64-GPL.txz
sudo tar xJf geminilake-gcc1220_glibc236_x86_64-GPL.txz -C /usr/local/

# Test toolchain
source .env
${CC} -o test-toolchain test-toolchain.c
./test-toolchain
```

### 2. Build Everything

```bash
# Using Makefile (recommended - parallel build)
make all

# Or step by step
make deps    # Build dependencies
make php     # Build PHP
make pecl    # Build PECL extensions
make package # Create SPK package
```

### 3. Using Individual Scripts

```bash
# Build dependencies manually
./build-deps.sh

# Configure PHP
./configure-php.sh

# Build PHP
cd downloads/php-8.3.28
make -j$(nproc)
make INSTALL_ROOT=$(pwd)/../../build_output/staging install

# Build PECL extensions
./build-pecl.sh

# Create SPK package
./package-spk.sh
```

## File Structure

```
build/
├── .env                   # Environment variables (TASK T014)
├── configure-php.sh       # PHP configuration script (TASK T009)
├── build-deps.sh          # Dependency builder (TASK T010)
├── Makefile               # Parallel build orchestration (TASK T011)
├── build-pecl.sh          # PECL extensions builder (TASK T012)
├── package-spk.sh         # SPK packager (TASK T013)
├── test-toolchain.c       # Toolchain verification (TASK T015)
├── README.md              # This file
├── downloads/             # Downloaded source archives
│   ├── php-8.3.28/
│   └── pecl/
├── build_output/          # Build artifacts
│   ├── src/               # Extracted dependency sources
│   ├── install/           # Compiled dependencies
│   └── staging/           # PHP installation staging
└── output/                # Final SPK packages
    └── PHP8328-8.3.28-0001.spk
```

## Scripts Overview

### `.env` - Environment Variables
Sets up cross-compilation environment:
- Toolchain paths (`TOOLCHAIN_ROOT`, `CC`, `CXX`, etc.)
- Build directories (`BUILD_ROOT`, `INSTALL_DIR`)
- Compiler flags (`CFLAGS`, `LDFLAGS`, `PKG_CONFIG_PATH`)

**Usage**: `source .env`

### `configure-php.sh` - PHP Configuration
Configures PHP 8.3.28 for cross-compilation with:
- Essential extensions (cli, fpm, opcache, mbstring, etc.)
- MySQL/PostgreSQL support
- OpenSSL, curl, zip, gd
- Intl, soap, sockets, bcmath

**Usage**: `./configure-php.sh`

### `build-deps.sh` - Dependency Builder
Cross-compiles PHP dependencies:
- oniguruma (regex library)
- libpng, libjpeg-turbo (image libraries)
- freetype (font rendering)
- libzip (zip support)
- ICU (internationalization)
- ImageMagick (image processing)

**Usage**: `./build-deps.sh`

### `Makefile` - Parallel Build
Orchestrates parallel dependency compilation:
- `make deps` - Build all dependencies in parallel
- `make php` - Configure and compile PHP
- `make pecl` - Build PECL extensions
- `make package` - Create SPK package
- `make clean` - Remove build artifacts
- `make clean-all` - Remove downloads and builds

**Usage**: `make [target]`

### `build-pecl.sh` - PECL Extensions
Builds PECL extensions using phpize:
- redis (6.0.2)
- memcached (3.2.0)
- imagick (3.7.0)
- xdebug (3.3.1)
- apcu (5.1.23)
- mongodb (1.17.2)

**Usage**: `./build-pecl.sh` (after building PHP)

### `package-spk.sh` - SPK Packager
Creates final Synology SPK package:
- Copies PHP binaries and extensions
- Includes frontend UI and backend API
- Strips debug symbols
- Calculates checksums
- Creates package.tgz and .spk archive

**Usage**: `./package-spk.sh`

### `test-toolchain.c` - Toolchain Test
Verifies cross-compilation toolchain:
- Tests system calls (uname, getpid)
- Tests file operations
- Tests memory allocation
- Displays compiler and system info

**Usage**:
```bash
${CC} -o test-toolchain test-toolchain.c
# Transfer to NAS and run
scp test-toolchain admin@your-nas:/tmp/
ssh admin@your-nas /tmp/test-toolchain
```

## Dependencies

The build requires these libraries (compiled by `build-deps.sh`):

| Library | Version | Purpose |
|---------|---------|---------|
| oniguruma | 6.9.9 | Regular expression support |
| libpng | 1.6.43 | PNG image support |
| libjpeg-turbo | 3.0.1 | JPEG image support |
| freetype | 2.13.2 | Font rendering (GD) |
| libzip | 1.10.1 | ZIP archive support |
| ICU | 74.2 | Internationalization (intl) |
| ImageMagick | 7.1.1-28 | Image processing (imagick) |

## Build Targets

### Minimal Build (Core PHP only)
```bash
source .env
./configure-php.sh
cd downloads/php-8.3.28
make -j$(nproc)
```

### Full Build (with dependencies)
```bash
make deps
make php
```

### Complete Package (everything)
```bash
make all
```

## Troubleshooting

### Toolchain not found
```bash
# Verify toolchain installation
ls -la /usr/local/x86_64-pc-linux-gnu/bin/
source .env
${CC} --version
```

### Configure fails - missing dependencies
```bash
# Check dependency installation
ls -la build_output/install/lib/
pkg-config --list-all
```

### Build fails with linking errors
```bash
# Verify LDFLAGS and library paths
echo $LDFLAGS
echo $LD_LIBRARY_PATH
ldd downloads/php-8.3.28/sapi/cli/php
```

### Extension .so files missing
```bash
# Verify extensions directory
find build_output/staging -name "*.so"
# Check PHP configuration
grep "extension_dir" downloads/php-8.3.28/php.ini-production
```

### SPK install fails on NAS
```bash
# Check SPK integrity
tar tf output/PHP8328-*.spk
# Verify INFO file
tar xf output/PHP8328-*.spk INFO -O
# Check logs on NAS
ssh admin@your-nas 'tail /var/log/packages/PHP8328.log'
```

## Build Times

Estimated compilation times on 4-core build VM:

- Dependencies: ~15 minutes
- PHP Core: ~10 minutes
- PECL extensions: ~5 minutes
- SPK packaging: <1 minute
- **Total**: ~30 minutes

## Output Files

After successful build:

```
output/
├── PHP8328-8.3.28-0001.spk    # Final SPK package (~25MB)
└── INSTALL.txt                # Installation instructions

build_output/staging/
├── usr/local/bin/
│   ├── php                    # PHP CLI
│   ├── php-fpm                # PHP-FPM
│   ├── phpize                 # Extension builder
│   └── php-config             # PHP configuration tool
└── usr/local/lib/php/extensions/
    └── no-debug-non-zts-20230831/
        ├── opcache.so
        ├── redis.so
        ├── imagick.so
        └── ... (100+ extensions)
```

## Next Steps

After building:

1. **Test locally**: `./build_output/staging/usr/local/bin/php -v`
2. **Upload SPK**: `scp output/PHP8328-*.spk admin@your-nas:/tmp/`
3. **Install via Package Center**: Manual Install
4. **Verify on NAS**: `/var/packages/PHP8328/target/bin/php -v`
5. **Test Web Station**: Create virtual host with PHP 8.3

## References

- [Synology Developer Guide](https://help.synology.com/developer-guide/)
- [PHP 8.3 Documentation](https://www.php.net/manual/en/)
- [PECL Package List](https://pecl.php.net/)
- [Project Quickstart](../specs/001-php-extension-manager/quickstart.md)
- [Research Document](../specs/001-php-extension-manager/research.md)
