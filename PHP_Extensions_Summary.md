# PHP 8.3.28 Extensions - Quick Reference Summary

## Overview

Total Extensions: **120**
- Essential: **35** (core functionality, always needed)
- Recommended: **50** (commonly used, broad compatibility)
- Optional: **35** (specialized use cases)

---

## Quick Category Breakdown

| Category | Essential | Recommended | Optional | Total |
|----------|-----------|-------------|----------|-------|
| Core Runtime | 7 | 0 | 0 | 7 |
| Database | 6 | 3 | 8 | 17 |
| Compression | 2 | 2 | 2 | 6 |
| Security | 5 | 0 | 1 | 6 |
| Text Processing | 4 | 2 | 1 | 7 |
| XML | 6 | 1 | 1 | 8 |
| Graphics | 2 | 1 | 1 | 4 |
| Networking | 1 | 5 | 6 | 12 |
| Caching | 1 | 3 | 4 | 8 |
| Math | 1 | 1 | 1 | 3 |
| Web Server | 2 | 3 | 0 | 5 |
| Other | 4 | 29 | 10 | 43 |

---

## User-Required Extensions (From Your List)

All 12 required extensions are included:

| Extension | Status | Priority | Category |
|-----------|--------|----------|----------|
| cli | Included (#8) | Essential | CLI |
| openssl | Included (#30) | Essential | Encryption |
| gd | Included (#51) | Essential | Graphics |
| mysql (mysqli) | Included (#13) | Essential | Database |
| PDO | Included (#20) | Essential | Database |
| mbstring | Included (#36) | Essential | Text Processing |
| tokenizer | Included (#39) | Essential | Text Processing |
| bcmath | Included (#75) | Essential | Math |
| xml | Included (#43) | Essential | XML |
| dom | Included (#48) | Essential | XML |
| curl | Included (#62) | Essential | Network |
| zip | Included (#25) | Essential | Compression |
| fpm | Included (#11) | Essential | Web Server |

---

## Top 35 Essential Extensions (Must-Have)

These 35 extensions form the core of PHP and are required by most web applications:

### Core Runtime (7)
1. Core
2. date
3. pcre
4. Reflection
5. SPL
6. standard
7. json

### Command Line (1)
8. cli

### Web Server (1)
11. fpm

### Database (6)
13. mysqli
14. mysqlnd
15. pdo_mysql
18. sqlite3
19. pdo_sqlite
20. pdo

### Compression (2)
24. zlib
25. zip

### Security (5)
30. openssl
31. sodium
32. hash
33. password
34. filter

### Text (4)
36. mbstring
37. iconv
38. ctype
39. tokenizer

### XML (6)
43. xml
44. libxml
45. SimpleXML
46. XMLReader
47. XMLWriter
48. dom

### Graphics (2)
51. gd
52. exif

### File System (2)
55. fileinfo
56. posix

### Network (1)
62. curl

### Performance (1)
70. opcache

### Math (1)
75. bcmath

### Session (1)
78. session

### Utilities (1)
91. phar

---

## Top 20 Recommended Extensions for NAS

Beyond the essentials, these 20 extensions provide the best value for a NAS environment:

### Database
16. pgsql (PostgreSQL)
17. pdo_pgsql
95. mongodb

### Compression
26. bz2
27. zstd

### Text & Internationalization
41. intl
42. gettext

### XML
49. xsl

### Graphics
53. imagick

### Networking
64. ftp
66. imap
68. ldap
69. soap

### Caching
71. apcu
72. redis
73. memcached

### Math
76. gmp

### Utilities
90. calendar
92. tidy
106. ffi

---

## Quick Install Commands

### Base Compilation

```bash
./configure \
    --prefix=/usr/local/php83 \
    --enable-fpm \
    --enable-cli \
    --enable-mbstring \
    --enable-bcmath \
    --enable-opcache \
    --enable-intl \
    --enable-soap \
    --enable-sockets \
    --with-curl \
    --with-openssl \
    --with-mysqli \
    --with-pdo-mysql \
    --with-zip \
    --with-zlib \
    --with-gd \
    --with-sodium
```

### PECL Extensions (Top Priority)

```bash
# Caching (critical for performance)
pecl install apcu
pecl install redis
pecl install memcached

# Image processing (for media handling)
pecl install imagick

# Database (for modern apps)
pecl install mongodb

# Debugging (for development)
pecl install xdebug

# Serialization (for efficiency)
pecl install igbinary
pecl install msgpack
```

---

## Framework-Specific Requirements

### WordPress (Minimum)
cli, openssl, gd/imagick, mysqli, pdo, mbstring, curl, dom, exif, fileinfo, hash, xml, zip, sodium

### Laravel (Minimum)
bcmath, ctype, curl, dom, fileinfo, json, mbstring, openssl, pcre, pdo, tokenizer, xml, zip

### Symfony (Minimum)
ctype, iconv, pcre, session, simplexml, tokenizer, intl, mbstring

### Nextcloud (Minimum)
gd/imagick, mbstring, intl, zip, openssl, fileinfo, pdo_mysql/pdo_pgsql, opcache, apcu, redis

---

## External Dependencies Summary

### Critical System Libraries

```bash
# Ubuntu/Debian package names
libxml2-dev          # XML processing
libssl-dev           # OpenSSL encryption
libcurl4-openssl-dev # cURL networking
libpng-dev           # PNG image support
libjpeg-dev          # JPEG image support
libfreetype6-dev     # Font rendering
libzip-dev           # ZIP archives
libbz2-dev           # Bzip2 compression
zlib1g-dev           # Zlib compression
libonig-dev          # Multibyte strings
libsqlite3-dev       # SQLite database
libmysqlclient-dev   # MySQL database
libpq-dev            # PostgreSQL database
libicu-dev           # Internationalization
libsodium-dev        # Modern encryption
libgmp-dev           # Math functions
```

---

## Extensions by Compilation Method

### Built-in (Always Available)
Core, date, pcre, Reflection, SPL, standard, json

### Enabled by Default (No flags needed)
ctype, fileinfo, filter, hash, phar, session, tokenizer, zlib, opcache, libxml, SimpleXML, XMLReader, XMLWriter, dom

### Require --enable Flags
bcmath, calendar, exif, ftp, gd, intl, pcntl, shmop, soap, sockets, sysvmsg, sysvsem, sysvshm, ffi, mbstring

### Require --with Flags (External Libraries)
bz2, curl, gmp, iconv, ldap, mysqli, openssl, pdo-mysql, pdo-pgsql, pgsql, readline, sodium, tidy, xsl, zip

### Require PECL Installation
apcu, redis, memcached, imagick, mongodb, xdebug, igbinary, msgpack, yaml, swoole, grpc, oauth, ssh2, amqp

---

## Storage Estimates

### Compiled PHP Binary
- Base: ~15-20 MB
- With all essential extensions: ~25-30 MB
- With recommended extensions: ~35-45 MB

### PECL Extensions
- Each extension: 100 KB - 2 MB
- Top 10 PECL extensions: ~15-20 MB total

### Total Package Size Estimate
- Minimal (35 essential): ~30 MB
- Standard (85 extensions): ~60 MB
- Complete (120 extensions): ~80-100 MB

---

## Configuration Priority

### php.ini Settings (Essential)
```ini
; Core
memory_limit = 256M
max_execution_time = 300
upload_max_filesize = 128M
post_max_size = 128M

; OPcache (Critical for performance)
opcache.enable=1
opcache.memory_consumption=256
opcache.interned_strings_buffer=16
opcache.max_accelerated_files=10000

; Security
expose_php = Off
disable_functions = exec,passthru,shell_exec,system,proc_open,popen

; Extensions
extension=apcu.so
extension=redis.so
extension=imagick.so
extension=mongodb.so
```

---

## Testing Commands

```bash
# List all extensions
php -m

# Check specific extension
php -m | grep opcache

# Verify configuration
php -i | grep "Configuration File"

# Test FPM
php-fpm -t

# Check for missing extensions
php -r "echo json_encode(get_loaded_extensions(), JSON_PRETTY_PRINT);"
```

---

## Maintenance Schedule

### Weekly
- Check for security advisories
- Monitor PECL extension updates

### Monthly
- Review PHP 8.3.x minor version releases
- Update PECL extensions

### Quarterly
- Full security audit
- Performance benchmarking
- Extension usage analysis

---

## Common Issues and Solutions

### Issue: Extension not loading
**Solution:** Check php.ini extension_dir setting and verify .so file exists

### Issue: Missing external library
**Solution:** Install corresponding -dev package (e.g., libicu-dev for intl)

### Issue: PECL install fails
**Solution:** Ensure php-dev package is installed and PATH is correct

### Issue: OPcache not working
**Solution:** Verify opcache.enable=1 in php.ini and restart PHP-FPM

---

## Quick Reference: Extension Numbers

| Extension | # | Extension | # | Extension | # |
|-----------|---|-----------|---|-----------|---|
| opcache | 70 | redis | 72 | apcu | 71 |
| imagick | 53 | xdebug | 86 | mongodb | 95 |
| igbinary | 83 | msgpack | 84 | memcached | 73 |
| intl | 41 | gmp | 76 | yaml | 85 |
| swoole | 88 | tidy | 92 | ffi | 106 |

(See full document for complete numbered list)

---

**For complete details, see:** `PHP_8.3.28_Extensions_Comprehensive_List.md`
