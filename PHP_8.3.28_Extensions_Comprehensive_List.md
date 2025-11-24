# PHP 8.3.28 Extensions - Comprehensive List for Synology NAS Package

## Executive Summary

This document provides a comprehensive list of 120 PHP 8.3.28 extensions recommended for inclusion in a Synology NAS package. Extensions are categorized by functionality, with details on compilation requirements, external dependencies, and priority levels.

**Total Extensions:** 120
- Essential: 35
- Recommended: 50
- Optional: 35

---

## 1. CORE EXTENSIONS (Always Compiled)

These extensions are integral to PHP and cannot be disabled.

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 1 | Core | Runtime | Core PHP functionality, error handling | N/A (Always compiled) | None | Essential |
| 2 | date | Date/Time | Date and time functions, timezone support | N/A (Always compiled) | None | Essential |
| 3 | pcre | Text Processing | Perl-Compatible Regular Expressions | N/A (Always compiled) | libpcre | Essential |
| 4 | Reflection | Runtime | Runtime class and method inspection | N/A (Always compiled) | None | Essential |
| 5 | SPL | Data Structures | Standard PHP Library (iterators, data structures) | N/A (Always compiled) | None | Essential |
| 6 | standard | Runtime | Standard functions (array, string, etc.) | N/A (Always compiled) | None | Essential |
| 7 | json | Data Format | JSON encoding and decoding (mandatory since PHP 8.0) | N/A (Always compiled) | None | Essential |

---

## 2. COMMAND LINE INTERFACE

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 8 | cli | CLI | Command-line interface SAPI | --enable-cli (default) | None | Essential |
| 9 | phpdbg | Debugging | Interactive PHP debugger | --enable-phpdbg | None | Recommended |
| 10 | readline | CLI | Command-line editing and history | --with-readline | libreadline-dev | Recommended |

---

## 3. WEB SERVER INTEGRATION

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 11 | fpm | Web Server | FastCGI Process Manager | --enable-fpm | None | Essential |
| 12 | cgi | Web Server | Common Gateway Interface | --enable-cgi | None | Recommended |

---

## 4. DATABASE EXTENSIONS

### 4.1 MySQL/MariaDB

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 13 | mysqli | Database | MySQL improved extension | --with-mysqli | libmysqlclient-dev | Essential |
| 14 | mysqlnd | Database | MySQL native driver | --enable-mysqlnd | None | Essential |
| 15 | pdo_mysql | Database | PDO driver for MySQL | --with-pdo-mysql | libmysqlclient-dev | Essential |

### 4.2 PostgreSQL

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 16 | pgsql | Database | PostgreSQL native functions | --with-pgsql | libpq-dev | Recommended |
| 17 | pdo_pgsql | Database | PDO driver for PostgreSQL | --with-pdo-pgsql | libpq-dev | Recommended |

### 4.3 SQLite

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 18 | sqlite3 | Database | SQLite3 native interface | --with-sqlite3 (default) | libsqlite3-dev | Essential |
| 19 | pdo_sqlite | Database | PDO driver for SQLite | Enabled by default | libsqlite3-dev | Essential |

### 4.4 Other Database Extensions

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 20 | pdo | Database | PHP Data Objects (base) | Enabled by default | None | Essential |
| 21 | odbc | Database | ODBC database access | --with-unixODBC | unixodbc-dev | Optional |
| 22 | pdo_odbc | Database | PDO driver for ODBC | --with-pdo-odbc | unixodbc-dev | Optional |
| 23 | dba | Database | Database abstraction layer | --enable-dba | None | Optional |

---

## 5. COMPRESSION AND ARCHIVE

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 24 | zlib | Compression | Gzip compression support | --with-zlib (default) | zlib1g-dev | Essential |
| 25 | zip | Archive | ZIP archive operations | --with-zip | libzip-dev | Essential |
| 26 | bz2 | Compression | Bzip2 compression | --with-bz2 | libbz2-dev | Recommended |
| 27 | zstd | Compression | Zstandard compression | --with-zstd | libzstd-dev | Recommended |
| 28 | lzf | Compression | LZF compression (PECL) | PECL: pecl install lzf | None | Optional |
| 29 | rar | Archive | RAR archive reading (PECL) | PECL: pecl install rar | None | Optional |

---

## 6. CRYPTOGRAPHY AND SECURITY

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 30 | openssl | Encryption | SSL/TLS, RSA, AES encryption | --with-openssl | libssl-dev | Essential |
| 31 | sodium | Encryption | Modern cryptography library (built-in PHP 7.2+) | Enabled by default | libsodium-dev | Essential |
| 32 | hash | Encryption | Hashing functions (MD5, SHA-256, etc.) | Enabled by default | None | Essential |
| 33 | password | Security | Password hashing API | Enabled by default | None | Essential |
| 34 | filter | Security | Input validation and sanitization | Enabled by default | None | Essential |
| 35 | gnupg | Encryption | GnuPG encryption (PECL) | PECL: pecl install gnupg | libgpgme-dev | Optional |

---

## 7. STRING AND TEXT PROCESSING

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 36 | mbstring | Text Processing | Multi-byte string support (UTF-8) | --enable-mbstring | libonig-dev | Essential |
| 37 | iconv | Text Processing | Character set conversion | --with-iconv | libiconv | Essential |
| 38 | ctype | Text Processing | Character type checking | --enable-ctype (default) | None | Essential |
| 39 | tokenizer | Text Processing | PHP tokenizer for code parsing | --enable-tokenizer (default) | None | Essential |
| 40 | pspell | Text Processing | Spell checking (moved to PECL in PHP 8.4) | --with-pspell | libpspell-dev | Optional |
| 41 | intl | Internationalization | ICU internationalization | --enable-intl | libicu-dev | Recommended |
| 42 | gettext | Internationalization | GNU gettext support | --with-gettext | gettext | Recommended |

---

## 8. XML PROCESSING

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 43 | xml | XML | XML parser | --enable-xml (default) | libxml2-dev | Essential |
| 44 | libxml | XML | LibXML base library | Enabled by default | libxml2-dev (>= 2.9.0) | Essential |
| 45 | SimpleXML | XML | Simple XML parsing | --enable-simplexml (default) | libxml2-dev | Essential |
| 46 | XMLReader | XML | Pull parser for XML | --enable-xmlreader (default) | libxml2-dev | Essential |
| 47 | XMLWriter | XML | XML generation | --enable-xmlwriter (default) | libxml2-dev | Essential |
| 48 | dom | XML | DOM document handling | --enable-dom (default) | libxml2-dev | Essential |
| 49 | xsl | XML | XSL transformation | --with-xsl | libxslt-dev | Recommended |
| 50 | xmlrpc | Web Services | XML-RPC protocol (moved to PECL PHP 8.0+) | PECL: pecl install xmlrpc | libxml2-dev | Optional |

---

## 9. IMAGE PROCESSING AND GENERATION

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 51 | gd | Graphics | 2D image manipulation | --with-gd | libgd-dev, libjpeg-dev, libpng-dev, libfreetype6-dev, libwebp-dev | Essential |
| 52 | exif | Graphics | EXIF metadata reading | --enable-exif | None | Essential |
| 53 | imagick | Graphics | ImageMagick interface (PECL) | PECL: pecl install imagick | libmagickwand-dev | Recommended |
| 54 | gmagick | Graphics | GraphicsMagick interface (PECL) | PECL: pecl install gmagick | libgraphicsmagick1-dev | Optional |

---

## 10. FILE SYSTEM AND I/O

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 55 | fileinfo | Filesystem | MIME type detection | --enable-fileinfo (default) | libmagic-dev | Essential |
| 56 | posix | System | POSIX functions | --enable-posix (default) | None | Essential |
| 57 | shmop | System | Shared memory operations | --enable-shmop | None | Recommended |
| 58 | sysvmsg | System | System V message queues | --enable-sysvmsg | None | Recommended |
| 59 | sysvsem | System | System V semaphores | --enable-sysvsem | None | Recommended |
| 60 | sysvshm | System | System V shared memory | --enable-sysvshm | None | Recommended |
| 61 | inotify | Filesystem | File system event monitoring (PECL) | PECL: pecl install inotify | None | Optional |

---

## 11. NETWORKING AND PROTOCOLS

### 11.1 HTTP and Web

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 62 | curl | Network | Multi-protocol data transfer (HTTP/FTP/etc.) | --with-curl | libcurl4-openssl-dev | Essential |
| 63 | sockets | Network | Low-level socket access | --enable-sockets | None | Recommended |
| 64 | ftp | Network | FTP client | --enable-ftp (default) | None | Recommended |
| 65 | ssh2 | Network | SSH2 protocol (PECL) | PECL: pecl install ssh2 | libssh2-dev | Optional |

### 11.2 Mail and Messaging

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 66 | imap | Mail | IMAP/POP3 email (moved to PECL PHP 8.4) | --with-imap | libc-client-dev, libkrb5-dev | Recommended |
| 67 | mailparse | Mail | Email parsing (PECL) | PECL: pecl install mailparse | None | Optional |

### 11.3 Directory Services

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 68 | ldap | Network | LDAP directory access | --with-ldap | libldap2-dev | Recommended |

### 11.4 Web Services

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 69 | soap | Web Services | SOAP protocol client/server | --enable-soap | libxml2-dev | Recommended |

---

## 12. CACHING AND PERFORMANCE

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 70 | opcache | Performance | Opcode caching (bundled with PHP) | --enable-opcache (default) | None | Essential |
| 71 | apcu | Caching | User-level data caching (PECL) | PECL: pecl install apcu | None | Recommended |
| 72 | redis | Caching | Redis client (PECL) | PECL: pecl install redis | None | Recommended |
| 73 | memcached | Caching | Memcached client (PECL) | PECL: pecl install memcached | libmemcached-dev | Recommended |
| 74 | memcache | Caching | Memcache client (PECL, legacy) | PECL: pecl install memcache | None | Optional |

---

## 13. MATHEMATICAL OPERATIONS

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 75 | bcmath | Math | Arbitrary precision mathematics | --enable-bcmath | None | Essential |
| 76 | gmp | Math | GNU Multiple Precision arithmetic | --with-gmp | libgmp-dev | Recommended |
| 77 | stats | Math | Statistical functions (PECL) | PECL: pecl install stats | None | Optional |

---

## 14. SESSION HANDLING

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 78 | session | Session | Session management | --enable-session (default) | None | Essential |

---

## 15. PROCESS CONTROL

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 79 | pcntl | Process Control | Process control (fork, signals) | --enable-pcntl | None | Recommended |
| 80 | parallel | Process Control | Parallel concurrency (PECL) | PECL: pecl install parallel | None | Optional |
| 81 | ev | Process Control | Event loop (PECL) | PECL: pecl install ev | libev-dev | Optional |
| 82 | event | Process Control | Libevent extension (PECL) | PECL: pecl install event | libevent-dev | Optional |

---

## 16. DATA SERIALIZATION

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 83 | igbinary | Serialization | Binary serialization (PECL) | PECL: pecl install igbinary | None | Recommended |
| 84 | msgpack | Serialization | MessagePack serialization (PECL) | PECL: pecl install msgpack | None | Recommended |
| 85 | yaml | Serialization | YAML parsing and emitting (PECL) | PECL: pecl install yaml | libyaml-dev | Optional |

---

## 17. DEBUGGING AND PROFILING

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 86 | xdebug | Debugging | Step debugger and profiler (PECL) | PECL: pecl install xdebug | None | Recommended |
| 87 | xhprof | Profiling | Hierarchical profiler (PECL) | PECL: pecl install xhprof | None | Optional |

---

## 18. ASYNC AND HIGH-PERFORMANCE

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 88 | swoole | Async | Asynchronous networking framework (PECL) | PECL: pecl install swoole | None | Optional |
| 89 | uv | Async | Libuv event loop (PECL) | PECL: pecl install uv | libuv-dev | Optional |

---

## 19. CALENDAR AND TIME

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 90 | calendar | Date/Time | Calendar conversion functions | --enable-calendar | None | Recommended |

---

## 20. MISCELLANEOUS UTILITIES

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 91 | phar | Archive | PHP Archive handling | --enable-phar (default) | None | Essential |
| 92 | tidy | HTML | HTML cleaning and repair | --with-tidy | libtidy-dev | Recommended |
| 93 | enchant | Text Processing | Spell checking abstraction | --with-enchant | libenchant-dev | Optional |
| 94 | snmp | Network | SNMP protocol | --with-snmp | libsnmp-dev | Optional |

---

## 21. NOSQL AND MODERN DATABASES (PECL)

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 95 | mongodb | Database | MongoDB driver (PECL) | PECL: pecl install mongodb | None | Recommended |
| 96 | cassandra | Database | Apache Cassandra driver (PECL) | PECL: pecl install cassandra | libuv-dev, libgmp-dev | Optional |

---

## 22. MESSAGE QUEUES

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 97 | amqp | Message Queue | RabbitMQ/AMQP (PECL) | PECL: pecl install amqp | librabbitmq-dev | Optional |
| 98 | stomp | Message Queue | STOMP protocol (PECL) | PECL: pecl install stomp | None | Optional |

---

## 23. GEOGRAPHICAL AND LOCATION

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 99 | geoip | Geography | Geographic IP lookup (PECL) | PECL: pecl install geoip | libgeoip-dev | Optional |

---

## 24. WEB FRAMEWORKS SUPPORT

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 100 | grpc | Web Services | gRPC framework (PECL) | PECL: pecl install grpc | None | Optional |

---

## 25. SEARCH ENGINES

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 101 | solr | Search | Apache Solr client (PECL) | PECL: pecl install solr | libcurl-dev, libxml2-dev | Optional |

---

## 26. ADDITIONAL FILE FORMATS

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 102 | dbase | Database | dBase database files | PECL: pecl install dbase | None | Optional |
| 103 | xlswriter | File Format | Excel file generation (PECL) | PECL: pecl install xlswriter | None | Optional |

---

## 27. ADDITIONAL NETWORKING

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 104 | oauth | Authentication | OAuth consumer (PECL) | PECL: pecl install oauth | libcurl-dev | Optional |
| 105 | http | Network | Extended HTTP support (PECL) | PECL: pecl install pecl_http | libcurl-dev, libevent-dev | Optional |

---

## 28. ADDITIONAL SYSTEM UTILITIES

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 106 | ffi | System | Foreign Function Interface | --enable-ffi | libffi-dev | Recommended |
| 107 | hrtime | System | High-resolution timing | Enabled by default (PHP 7.3+) | None | Recommended |
| 108 | dio | System | Direct I/O functions (PECL) | PECL: pecl install dio | None | Optional |

---

## 29. ADDITIONAL PERFORMANCE

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 109 | yac | Caching | Yet Another Cache (PECL) | PECL: pecl install yac | None | Optional |
| 110 | wincache | Caching | Windows cache (Windows only) | N/A (Windows specific) | None | Optional |

---

## 30. SPECIALIZED EXTENSIONS

| # | Extension | Category | Description | Compilation Flag | External Dependencies | Priority |
|---|-----------|----------|-------------|------------------|----------------------|----------|
| 111 | ds | Data Structures | Efficient data structures (PECL) | PECL: pecl install ds | None | Optional |
| 112 | trader | Financial | Technical analysis for traders (PECL) | PECL: pecl install trader | None | Optional |
| 113 | quickhash | Data Structures | Quick hash functions (PECL) | PECL: pecl install quickhash | None | Optional |
| 114 | raphf | HTTP | Resource and persistent handles (PECL) | PECL: pecl install raphf | None | Optional |
| 115 | propro | HTTP | Property proxy (PECL) | PECL: pecl install propro | None | Optional |
| 116 | sync | Synchronization | Cross-platform sync objects (PECL) | PECL: pecl install sync | None | Optional |
| 117 | uopz | Testing | User operations for Zend (PECL) | PECL: pecl install uopz | None | Optional |
| 118 | uploadprogress | Upload | Upload progress tracking (PECL) | PECL: pecl install uploadprogress | None | Optional |
| 119 | v8js | JavaScript | V8 JavaScript engine (PECL) | PECL: pecl install v8js | libv8-dev | Optional |
| 120 | varnish | Caching | Varnish cache client (PECL) | PECL: pecl install varnish | libvarnishapi-dev | Optional |

---

## SUMMARY BY CATEGORY

### Database (17 extensions)
Essential: mysqli, mysqlnd, pdo_mysql, sqlite3, pdo_sqlite, pdo
Recommended: pgsql, pdo_pgsql, mongodb
Optional: odbc, pdo_odbc, dba, cassandra, dbase

### Compression and Archive (6 extensions)
Essential: zlib, zip
Recommended: bz2, zstd
Optional: lzf, rar

### Cryptography and Security (6 extensions)
Essential: openssl, sodium, hash, password, filter
Optional: gnupg

### Text Processing (7 extensions)
Essential: mbstring, iconv, ctype, tokenizer
Recommended: intl, gettext
Optional: pspell

### XML Processing (8 extensions)
Essential: xml, libxml, SimpleXML, XMLReader, XMLWriter, dom
Recommended: xsl
Optional: xmlrpc

### Image Processing (4 extensions)
Essential: gd, exif
Recommended: imagick
Optional: gmagick

### Networking (12 extensions)
Essential: curl
Recommended: sockets, ftp, imap, ldap, soap
Optional: ssh2, mailparse, snmp, oauth, http, grpc

### Caching and Performance (6 extensions)
Essential: opcache
Recommended: apcu, redis, memcached
Optional: memcache, yac, wincache, varnish

### Mathematical (3 extensions)
Essential: bcmath
Recommended: gmp
Optional: stats, trader

### Web Server (3 extensions)
Essential: fpm, cli
Recommended: cgi, phpdbg, readline

### Process Control (5 extensions)
Recommended: pcntl
Optional: parallel, ev, event, sync

### Serialization (3 extensions)
Recommended: igbinary, msgpack
Optional: yaml

### Debugging (2 extensions)
Recommended: xdebug
Optional: xhprof, uopz

### Async/High-Performance (2 extensions)
Optional: swoole, uv

### Message Queues (2 extensions)
Optional: amqp, stomp

### Other Utilities (32 extensions)
Essential: Core, date, pcre, Reflection, SPL, standard, json, fileinfo, posix, phar, session
Recommended: calendar, tidy, ffi, hrtime, shmop, sysvmsg, sysvsem, sysvshm
Optional: Various specialized extensions

---

## COMPILATION NOTES FOR SYNOLOGY NAS

### 1. Essential System Libraries Required

```bash
# Debian/Ubuntu package names (adjust for Synology toolchain)
apt-get install -y \
    build-essential \
    autoconf automake libtool \
    pkg-config \
    libxml2-dev \
    libssl-dev \
    libcurl4-openssl-dev \
    libpng-dev libjpeg-dev libfreetype6-dev libwebp-dev libgd-dev \
    libzip-dev \
    libbz2-dev \
    zlib1g-dev \
    libonig-dev \
    libreadline-dev \
    libsqlite3-dev \
    libpq-dev \
    libmysqlclient-dev \
    libicu-dev \
    libldap2-dev \
    libc-client-dev libkrb5-dev \
    libmagickwand-dev \
    libtidy-dev \
    libsodium-dev \
    libgmp-dev \
    libyaml-dev \
    libmemcached-dev \
    libssh2-dev \
    libffi-dev \
    libxslt-dev \
    libmagic-dev
```

### 2. Recommended Configure Command

```bash
./configure \
    --prefix=/usr/local/php83 \
    --with-config-file-path=/usr/local/php83/etc \
    --enable-fpm \
    --with-fpm-user=www \
    --with-fpm-group=www \
    --enable-cli \
    --enable-mbstring \
    --enable-bcmath \
    --enable-calendar \
    --enable-exif \
    --enable-ftp \
    --enable-gd \
    --enable-intl \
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
    --with-gmp \
    --with-iconv \
    --with-ldap \
    --with-mysqli \
    --with-openssl \
    --with-pdo-mysql \
    --with-pdo-pgsql \
    --with-pgsql \
    --with-readline \
    --with-sodium \
    --with-tidy \
    --with-xsl \
    --with-zip \
    --with-zlib \
    --enable-ffi
```

### 3. PECL Extensions Installation (Post-Compilation)

```bash
# Caching
pecl install apcu
pecl install redis
pecl install memcached

# Image Processing
pecl install imagick

# Debugging
pecl install xdebug

# Serialization
pecl install igbinary
pecl install msgpack

# Database
pecl install mongodb

# Performance
pecl install swoole

# Data Structures
pecl install ds
```

### 4. Extensions Enabled by Default

The following extensions are compiled into PHP by default and cannot be disabled:
- Core
- date
- pcre
- Reflection
- SPL
- standard
- json

### 5. Extensions Requiring Explicit --enable Flags

- bcmath
- calendar
- exif
- ftp
- gd
- intl
- opcache
- pcntl
- shmop
- soap
- sockets
- sysvmsg
- sysvsem
- sysvshm
- ffi

### 6. Extensions Requiring --with Flags (External Libraries)

- bz2 (libbz2)
- curl (libcurl)
- gmp (libgmp)
- iconv (libiconv)
- ldap (libldap)
- mysqli (libmysqlclient)
- openssl (libssl)
- pdo-mysql (libmysqlclient)
- pdo-pgsql (libpq)
- pgsql (libpq)
- readline (libreadline)
- sodium (libsodium)
- tidy (libtidy)
- xsl (libxslt)
- zip (libzip)
- zlib (zlib)

---

## WEB APPLICATION FRAMEWORK REQUIREMENTS

### WordPress
**Essential:** json, mysqli, mbstring, curl, dom, exif, fileinfo, hash, imagick/gd, openssl, xml, zip
**Recommended:** intl, sodium, xmlreader, filter

### Laravel
**Essential:** bcmath, ctype, curl, dom, fileinfo, json, mbstring, openssl, pcre, pdo, tokenizer, xml
**Recommended:** redis, opcache, intl, zip, gmp

### Symfony
**Essential:** ctype, iconv, pcre, session, simplexml, tokenizer
**Recommended:** intl, mbstring, sodium, apcu, opcache

### Drupal
**Essential:** gd/imagick, json, mbstring, xml, pdo_mysql/pdo_pgsql, openssl, opcache
**Recommended:** apcu, uploadprogress

### Nextcloud
**Essential:** gd/imagick, mbstring, intl, zip, openssl, fileinfo, pdo_mysql/pdo_pgsql, opcache, apcu
**Recommended:** redis, sodium, bcmath

### Magento
**Essential:** bcmath, ctype, curl, dom, gd, hash, iconv, intl, mbstring, openssl, pdo_mysql, simplexml, soap, xsl, zip
**Recommended:** opcache, redis, sodium

---

## PRIORITY DEFINITIONS

### Essential (35 extensions)
Core functionality required by PHP and most web applications. These should always be included.

### Recommended (50 extensions)
Extensions commonly used by popular frameworks and applications. Include for broad compatibility.

### Optional (35 extensions)
Specialized extensions for specific use cases. Include based on target user needs and available resources.

---

## TESTING CHECKLIST

After compilation, verify extension loading:

```bash
# List all loaded extensions
php -m

# Check specific extension
php -m | grep opcache

# Generate detailed info
php -i | grep -i "extension"

# Test FPM
php-fpm -t
```

---

## MAINTENANCE NOTES

1. **Security Updates**: Monitor php.net and PECL for security advisories
2. **PECL Extensions**: May lag behind PHP releases; test compatibility
3. **Removed Extensions**: IMAP, OCI8, PDO_OCI, pspell moved to PECL in PHP 8.4
4. **PIE Transition**: PECL deprecated; PHP Installer for Extensions (PIE) is the new standard

---

## REFERENCES AND SOURCES

1. [PHP Manual - Extension List](https://www.php.net/manual/en/extensions.php)
2. [PHP Manual - Configure Options](https://www.php.net/manual/en/configure.about.php)
3. [PECL - PHP Extension Community Library](https://pecl.php.net/)
4. [WordPress PHP Extensions Requirements](https://webaloha.co/php-extensions-for-wordpress/)
5. [Laravel Installation Requirements](https://stackoverflow.com/questions/40815984/how-to-install-all-required-php-extensions-for-laravel)
6. [Symfony Requirements](https://symfony.com/doc/current/setup.html)
7. [PHP Watch - Compile PHP from Source](https://php.watch/articles/compile-php-ubuntu)
8. [CloudLinux ALT-PHP 8.3 Extensions](https://cloudlinux.zendesk.com/hc/en-us/articles/13905127168796-Which-PHP-extensions-are-available-for-ALT-PHP-8-3)
9. [PHP Caching Extensions Guide](https://devdojo.com/post/garry-williams/caching-techniques-in-php-memcached-redis-and-apcu)
10. [Modern PHP Encryption with Sodium](https://php.watch/articles/modern-php-encryption-decryption-sodium)

---

**Document Version:** 1.0
**Last Updated:** 2025-11-24
**Target PHP Version:** 8.3.28
**Target Platform:** Synology NAS (DSM 7.x)
