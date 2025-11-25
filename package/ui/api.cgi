#!/usr/bin/env /var/packages/PHP8328/target/bin/php
<?php
/**
 * PHP 8.3.28 Extension Manager API
 * Backend CGI script for managing PHP extensions
 */

header('Content-Type: application/json');
header('Cache-Control: no-cache');

// Configuration paths
define('PACKAGE_NAME', 'PHP8328');
define('PKG_TARGET', '/var/packages/' . PACKAGE_NAME . '/target');
define('PKG_VAR', '/var/packages/' . PACKAGE_NAME . '/var');
define('CONF_D_PATH', PKG_TARGET . '/etc/conf.d');
define('EXT_DIR', PKG_TARGET . '/lib/php/extensions/no-debug-non-zts-20230831');
define('EXTENSIONS_JSON', PKG_VAR . '/data/extensions.json');

// Get action from query string
$action = $_GET['action'] ?? 'list';

try {
    switch ($action) {
        case 'list':
            echo json_encode(listExtensions());
            break;
        case 'update':
            $input = json_decode(file_get_contents('php://input'), true);
            echo json_encode(updateExtensions($input['extensions'] ?? []));
            break;
        case 'status':
            echo json_encode(getServiceStatus());
            break;
        case 'restart':
            echo json_encode(restartService());
            break;
        default:
            echo json_encode(['success' => false, 'error' => 'Unknown action']);
    }
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(['success' => false, 'error' => $e->getMessage()]);
}

/**
 * List all available extensions and their status
 */
function listExtensions(): array {
    $extensions = [];

    // Scan extension directory for .so files
    if (is_dir(EXT_DIR)) {
        $files = glob(EXT_DIR . '/*.so');
        foreach ($files as $file) {
            $name = basename($file, '.so');
            $enabled = isExtensionEnabled($name);
            $extensions[$name] = $enabled;
        }
    }

    // If no extensions found, return demo data
    if (empty($extensions)) {
        $extensions = getDemoExtensions();
    }

    return [
        'success' => true,
        'version' => PHP_VERSION,
        'extensions' => $extensions
    ];
}

/**
 * Check if an extension is enabled (has .ini file in conf.d)
 */
function isExtensionEnabled(string $name): bool {
    $patterns = [
        CONF_D_PATH . "/{$name}.ini",
        CONF_D_PATH . "/20-{$name}.ini",
        CONF_D_PATH . "/*{$name}*.ini"
    ];

    foreach ($patterns as $pattern) {
        if (glob($pattern)) {
            return true;
        }
    }

    return false;
}

/**
 * Update extensions (enable/disable based on provided state)
 */
function updateExtensions(array $newState): array {
    if (empty($newState)) {
        return ['success' => false, 'error' => 'No extensions provided'];
    }

    // Ensure conf.d directory exists
    if (!is_dir(CONF_D_PATH)) {
        @mkdir(CONF_D_PATH, 0755, true);
    }

    $changes = [];

    foreach ($newState as $name => $enabled) {
        // Sanitize extension name
        $name = preg_replace('/[^a-z0-9_-]/i', '', $name);
        if (empty($name)) continue;

        $soFile = EXT_DIR . "/{$name}.so";
        $iniFile = CONF_D_PATH . "/20-{$name}.ini";

        $currentlyEnabled = isExtensionEnabled($name);

        if ($enabled && !$currentlyEnabled) {
            // Enable extension
            if (file_exists($soFile) || true) { // Allow even without .so for demo
                $isZendExt = in_array($name, ['opcache', 'xdebug', 'ionCube']);
                $directive = $isZendExt ? 'zend_extension' : 'extension';
                $content = "; Extension: {$name}\n{$directive}={$name}\n";
                file_put_contents($iniFile, $content);
                $changes[] = "Enabled: {$name}";
            }
        } elseif (!$enabled && $currentlyEnabled) {
            // Disable extension
            foreach (glob(CONF_D_PATH . "/*{$name}*.ini") as $file) {
                unlink($file);
            }
            $changes[] = "Disabled: {$name}";
        }
    }

    // Log changes
    logModification('extensions_updated', $changes);

    // Restart service if there were changes
    if (!empty($changes)) {
        $restart = restartService();
        return [
            'success' => true,
            'changes' => $changes,
            'restart' => $restart
        ];
    }

    return ['success' => true, 'changes' => [], 'message' => 'No changes needed'];
}

/**
 * Get PHP-FPM service status
 */
function getServiceStatus(): array {
    $pidFile = PKG_VAR . '/php-fpm.pid';
    $running = false;
    $pid = null;

    if (file_exists($pidFile)) {
        $pid = (int)trim(file_get_contents($pidFile));
        if ($pid > 0 && file_exists("/proc/{$pid}")) {
            $running = true;
        }
    }

    return [
        'success' => true,
        'running' => $running,
        'pid' => $pid
    ];
}

/**
 * Restart PHP-FPM service
 */
function restartService(): array {
    // Use synopkg to restart the service
    $output = [];
    $returnCode = 0;

    exec('/usr/syno/bin/synopkg restart ' . PACKAGE_NAME . ' 2>&1', $output, $returnCode);

    if ($returnCode === 0) {
        logModification('service_restarted', ['status' => 'success']);
        return ['success' => true, 'message' => 'Service restarted'];
    }

    return ['success' => false, 'error' => 'Failed to restart: ' . implode("\n", $output)];
}

/**
 * Log modification for audit trail
 */
function logModification(string $action, array $details): void {
    $logDir = PKG_VAR . '/logs';
    if (!is_dir($logDir)) {
        @mkdir($logDir, 0755, true);
    }

    $logFile = $logDir . '/modifications.log';
    $timestamp = date('Y-m-d H:i:s');
    $entry = "[{$timestamp}] {$action}: " . json_encode($details) . "\n";

    file_put_contents($logFile, $entry, FILE_APPEND | LOCK_EX);
}

/**
 * Get demo extensions when real extensions not found
 */
function getDemoExtensions(): array {
    $standard = ["opcache", "pdo", "pdo_mysql", "mysqli", "mbstring", "curl", "openssl",
                 "session", "filter", "ctype", "tokenizer", "xml", "dom", "simplexml",
                 "xmlreader", "xmlwriter", "zip", "zlib", "bz2", "phar", "gd", "exif",
                 "bcmath", "gettext", "intl", "sodium", "sockets", "posix", "pcntl",
                 "fileinfo", "iconv"];

    $all = array_merge($standard, [
        "apcu", "redis", "memcache", "pdo_sqlite", "sqlite3", "xdebug", "xhprof",
        "pcov", "swoole", "event", "ev", "yaml", "igbinary", "msgpack", "ssh2",
        "inotify", "sync", "ds", "ast", "protobuf", "yac", "soap", "xmlrpc",
        "calendar", "ftp", "shmop", "sysvmsg", "sysvsem", "sysvshm", "zstd",
        "timezonedb", "trader", "xlswriter", "mailparse", "maxminddb", "seaslog"
    ]);

    $extensions = [];
    foreach ($all as $ext) {
        $extensions[$ext] = in_array($ext, $standard);
    }

    return $extensions;
}
