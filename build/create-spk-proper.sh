#!/bin/bash
set -e

BUILD_ROOT=/home/claude/php8.3-synology-build/build
INSTALL_PREFIX="$BUILD_ROOT/build_output/install_shared"
SPK_WORK="$BUILD_ROOT/spk_proper"
SPK_FINAL="$BUILD_ROOT/spk_final"
VERSION="8.3.28"
BUILD_NUM="0012"

echo "=== Creating Proper SPK Package for DSM 7 ==="
echo "Version: $VERSION-$BUILD_NUM"
echo ""

# Clean work directory
rm -rf "$SPK_WORK"
mkdir -p "$SPK_WORK/package"

# =========================================
# 1. Create package.tgz (target directory)
# =========================================
echo "Creating package content (target directory)..."
PACKAGE_DIR="$SPK_WORK/package"

# Copy PHP installation
cp -a "$INSTALL_PREFIX"/* "$PACKAGE_DIR/"

# Create required directories for DSM 7
mkdir -p "$PACKAGE_DIR/etc/conf.d"
mkdir -p "$PACKAGE_DIR/ui"

# Copy php-fpm.conf
cp "$SPK_FINAL/conf/php-fpm.conf" "$PACKAGE_DIR/etc/"

# Copy extensions.json
cp "$SPK_FINAL/conf/extensions.json" "$PACKAGE_DIR/etc/"

# Create php.ini with proper DSM 7 paths
cat > "$PACKAGE_DIR/etc/php.ini" << 'EOFINI'
[PHP]
engine = On
short_open_tag = Off
precision = 14
output_buffering = 4096
zlib.output_compression = Off
implicit_flush = Off
serialize_precision = -1
disable_functions =
disable_classes =
zend.enable_gc = On
zend.exception_ignore_args = On
expose_php = Off
max_execution_time = 300
max_input_time = 60
memory_limit = 256M
error_reporting = E_ALL & ~E_DEPRECATED & ~E_STRICT
display_errors = Off
display_startup_errors = Off
log_errors = On
log_errors_max_len = 1024
ignore_repeated_errors = Off
ignore_repeated_source = Off
report_memleaks = On
variables_order = "GPCS"
request_order = "GP"
register_argc_argv = Off
auto_globals_jit = On
post_max_size = 64M
auto_prepend_file =
auto_append_file =
default_mimetype = "text/html"
default_charset = "UTF-8"
doc_root =
user_dir =
enable_dl = Off
file_uploads = On
upload_max_filesize = 64M
max_file_uploads = 20
allow_url_fopen = On
allow_url_include = Off
default_socket_timeout = 60

extension_dir = /var/packages/PHP8328/target/lib/php/extensions/no-debug-non-zts-20230831

[CLI Server]
cli_server.color = On

[Date]
date.timezone = UTC

[Session]
session.save_handler = files
session.save_path = "/var/packages/PHP8328/var/sessions"
session.use_strict_mode = 0
session.use_cookies = 1
session.use_only_cookies = 1
session.name = PHPSESSID
session.auto_start = 0
session.cookie_lifetime = 0
session.cookie_path = /
session.cookie_domain =
session.cookie_httponly = 1
session.serialize_handler = php
session.gc_probability = 1
session.gc_divisor = 1000
session.gc_maxlifetime = 1440
session.cache_limiter = nocache
session.cache_expire = 180
session.use_trans_sid = 0
session.sid_length = 26
session.sid_bits_per_character = 5

[opcache]
opcache.enable=1
opcache.enable_cli=0
opcache.memory_consumption=128
opcache.interned_strings_buffer=8
opcache.max_accelerated_files=10000
opcache.validate_timestamps=1
opcache.revalidate_freq=60
opcache.save_comments=1

[Assertion]
zend.assertions = -1
EOFINI

# Create package.tgz
echo "Creating package.tgz..."
cd "$PACKAGE_DIR"
tar czf "$SPK_WORK/package.tgz" .

# =========================================
# 2. Create INFO file (DSM 7 format)
# =========================================
echo "Creating INFO file..."
cat > "$SPK_WORK/INFO" << EOFINFO
package="PHP8328"
version="$VERSION-$BUILD_NUM"
os_min_ver="7.0-40000"
arch="geminilake"
displayname="PHP 8.3.28"
displayname_fre="PHP 8.3.28"
displayname_ger="PHP 8.3.28"
displayname_chs="PHP 8.3.28"
description="PHP 8.3.28 with Extension Manager for Synology NAS. Full-featured PHP interpreter with FPM support and 89 shared extensions. All extensions as .so files for dynamic enable/disable via DSM."
description_fre="PHP 8.3.28 avec gestionnaire d extensions pour Synology NAS. Interpreteur PHP complet avec support FPM et 89 extensions en modules partages."
description_ger="PHP 8.3.28 mit Erweiterungsmanager fur Synology NAS. Vollstandiger PHP-Interpreter mit FPM-Unterstutzung und 89 Shared-Extensions."
description_chs="PHP 8.3.28 扩展管理器，适用于 Synology NAS。功能完整的 PHP 解释器，支持 FPM 和 89 个共享扩展模块。"
maintainer="Community"
maintainer_url="https://github.com"
distributor="SynoCommunity"
distributor_url="https://synocommunity.com"
support_url="https://github.com/issues"
thirdparty="yes"
startable="yes"
dsmuidir="ui"
dsmappname="SYNO.SDS.PHP8328.Application"
adminport="9083"
adminurl="/index.html"
support_center="no"
install_dep_packages=""
install_conflict_packages=""
silent_install="no"
silent_upgrade="no"
silent_uninstall="no"
changelog="PHP 8.3.28 with 89 shared extensions (all as .so) for Synology DSM 7"
extractsize="250000"
EOFINFO

# =========================================
# 3. Create scripts directory
# =========================================
echo "Creating scripts..."
mkdir -p "$SPK_WORK/scripts"

# Copy scripts from uploaded files
cp "$SPK_FINAL/scripts/preinst" "$SPK_WORK/scripts/"
cp "$SPK_FINAL/scripts/postinst" "$SPK_WORK/scripts/"
cp "$SPK_FINAL/scripts/preuninst" "$SPK_WORK/scripts/"
cp "$SPK_FINAL/scripts/postuninst" "$SPK_WORK/scripts/"
cp "$SPK_FINAL/scripts/start-stop-status" "$SPK_WORK/scripts/"

# Set correct permissions (755 for scripts)
chmod 755 "$SPK_WORK/scripts"/*

# =========================================
# 4. Create conf directory (DSM 7 mandatory)
# =========================================
echo "Creating conf directory..."
mkdir -p "$SPK_WORK/conf"

# privilege file (DSM 7 mandatory)
cp "$SPK_FINAL/conf/privilege" "$SPK_WORK/conf/"

# resource file (Web Station integration)
cp "$SPK_FINAL/conf/resource" "$SPK_WORK/conf/"

# protocol file
cp "$SPK_FINAL/conf/protocol" "$SPK_WORK/conf/"

# Set correct permissions (644 for conf files)
chmod 644 "$SPK_WORK/conf"/*

# =========================================
# 5. Create WIZARD_UIFILES directory
# =========================================
echo "Creating wizard files..."
mkdir -p "$SPK_WORK/WIZARD_UIFILES"
cp "$SPK_FINAL/WIZARD_UIFILES/install_uifile" "$SPK_WORK/WIZARD_UIFILES/"
chmod 644 "$SPK_WORK/WIZARD_UIFILES"/*

# =========================================
# 6. Create LICENSE file
# =========================================
echo "Creating LICENSE..."
cp "$SPK_FINAL/LICENSE" "$SPK_WORK/"
chmod 644 "$SPK_WORK/LICENSE"

# =========================================
# 7. Create package icons (72x72 and 256x256 PNG)
# =========================================
echo "Creating package icons..."

# Create a simple 72x72 blue icon with PHP text
if command -v convert &> /dev/null; then
    convert -size 72x72 xc:'#4F5B93' -fill white -gravity center \
        -font DejaVu-Sans-Bold -pointsize 20 -annotate 0 "PHP" \
        "$SPK_WORK/PACKAGE_ICON.PNG" 2>/dev/null || true
    convert -size 256x256 xc:'#4F5B93' -fill white -gravity center \
        -font DejaVu-Sans-Bold -pointsize 60 -annotate 0 "PHP\n8.3" \
        "$SPK_WORK/PACKAGE_ICON_256.PNG" 2>/dev/null || true
fi

# Fallback: create minimal valid PNG files
if [ ! -f "$SPK_WORK/PACKAGE_ICON.PNG" ]; then
    # Minimal 1x1 PNG (will show as placeholder)
    printf '\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR\x00\x00\x00H\x00\x00\x00H\x08\x02\x00\x00\x00\x00\xa6\x00\x00\x00\x0cIDATx\x9cc\xfc\xff\xff?\x03\x00\x00\xff\xff\x03\x00\x03\x00\x01\xff\x91\x8fQ\x00\x00\x00\x00IEND\xaeB`\x82' > "$SPK_WORK/PACKAGE_ICON.PNG"
fi

if [ ! -f "$SPK_WORK/PACKAGE_ICON_256.PNG" ]; then
    cp "$SPK_WORK/PACKAGE_ICON.PNG" "$SPK_WORK/PACKAGE_ICON_256.PNG"
fi

chmod 644 "$SPK_WORK/PACKAGE_ICON.PNG" "$SPK_WORK/PACKAGE_ICON_256.PNG"

# =========================================
# 8. Create final SPK (tar archive, no compression)
# =========================================
echo ""
echo "Creating final SPK package..."
cd "$SPK_WORK"

# SPK file order: INFO first, then package.tgz, then other files alphabetically
# DSM 7 expects: INFO, icons, LICENSE, package.tgz, scripts, conf, WIZARD_UIFILES
tar cf "$BUILD_ROOT/PHP8328-$VERSION-$BUILD_NUM-geminilake.spk" \
    INFO \
    PACKAGE_ICON.PNG \
    PACKAGE_ICON_256.PNG \
    LICENSE \
    package.tgz \
    scripts \
    conf \
    WIZARD_UIFILES

# =========================================
# 9. Show results
# =========================================
echo ""
echo "========================================"
echo "SPK Package Created Successfully!"
echo "========================================"
ls -lh "$BUILD_ROOT/PHP8328-$VERSION-$BUILD_NUM-geminilake.spk"
echo ""

echo "SPK Contents (in order):"
tar -tvf "$BUILD_ROOT/PHP8328-$VERSION-$BUILD_NUM-geminilake.spk"
echo ""

# Extensions count
EXT_DIR="$INSTALL_PREFIX/lib/php/extensions/no-debug-non-zts-20230831"
EXT_COUNT=$(ls "$EXT_DIR"/*.so 2>/dev/null | wc -l)
echo "PECL Extensions included: $EXT_COUNT"
ls "$EXT_DIR"/*.so 2>/dev/null | xargs -n1 basename | sort
echo ""

echo "Package ready for installation on Synology DS920+ (Geminilake, DSM 7.x)"
