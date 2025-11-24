<?php
/**
 * PhpConfig Model
 * Task T024
 *
 * Represents read-only PHP configuration information as defined in data-model.md
 * Values are read from php.ini and PHP runtime
 *
 * @package PHP8328\Models
 */

namespace PHP8328\Models;

class PhpConfig
{
    /**
     * PHP version (e.g., "8.3.28")
     * @var string
     */
    private readonly string $version;

    /**
     * Path to php.ini file
     * @var string
     */
    private readonly string $ini_path;

    /**
     * Path to conf.d directory
     * @var string
     */
    private readonly string $conf_d_path;

    /**
     * PHP extension directory path
     * @var string
     */
    private readonly string $extension_dir;

    /**
     * Memory limit setting (e.g., "256M")
     * @var string
     */
    private readonly string $memory_limit;

    /**
     * Maximum upload file size (e.g., "64M")
     * @var string
     */
    private readonly string $upload_max_filesize;

    /**
     * Maximum POST data size (e.g., "64M")
     * @var string
     */
    private readonly string $post_max_size;

    /**
     * Maximum execution time in seconds
     * @var int
     */
    private readonly int $max_execution_time;

    /**
     * Timezone setting (e.g., "UTC")
     * @var string
     */
    private readonly string $timezone;

    /**
     * Error reporting level
     * @var int
     */
    private readonly int $error_reporting;

    /**
     * Display errors setting
     * @var bool
     */
    private readonly bool $display_errors;

    /**
     * PHP-FPM socket path
     * @var string
     */
    private readonly string $fpm_socket;

    /**
     * Constructor - loads PHP configuration
     *
     * @param string|null $php_binary Path to PHP binary (defaults to /var/packages/PHP8328/target/bin/php)
     */
    public function __construct(?string $php_binary = null)
    {
        $php_binary = $php_binary ?? '/var/packages/PHP8328/target/bin/php';

        // Get PHP version
        $this->version = $this->getPhpVersion($php_binary);

        // Get configuration paths
        $this->ini_path = $this->getIniPath($php_binary);
        $this->conf_d_path = $this->getConfDPath($php_binary);
        $this->extension_dir = $this->getExtensionDir($php_binary);

        // Get configuration values
        $this->memory_limit = $this->getIniValue($php_binary, 'memory_limit');
        $this->upload_max_filesize = $this->getIniValue($php_binary, 'upload_max_filesize');
        $this->post_max_size = $this->getIniValue($php_binary, 'post_max_size');
        $this->max_execution_time = (int)$this->getIniValue($php_binary, 'max_execution_time');
        $this->timezone = $this->getIniValue($php_binary, 'date.timezone') ?: 'UTC';
        $this->error_reporting = (int)$this->getIniValue($php_binary, 'error_reporting');
        $this->display_errors = (bool)$this->getIniValue($php_binary, 'display_errors');

        // FPM socket path
        $this->fpm_socket = '/run/php-fpm/php83-fpm.sock';
    }

    /**
     * Get PHP version by executing php binary
     *
     * @param string $php_binary
     * @return string
     */
    private function getPhpVersion(string $php_binary): string
    {
        $output = shell_exec(escapeshellarg($php_binary) . ' -r "echo PHP_VERSION;"');
        return trim($output ?: 'unknown');
    }

    /**
     * Get php.ini path
     *
     * @param string $php_binary
     * @return string
     */
    private function getIniPath(string $php_binary): string
    {
        $output = shell_exec(escapeshellarg($php_binary) . ' --ini | grep "Loaded Configuration File"');
        if (preg_match('/:\s*(.+)$/', $output, $matches)) {
            return trim($matches[1]);
        }
        return '/var/packages/PHP8328/target/etc/php.ini';
    }

    /**
     * Get conf.d directory path
     *
     * @param string $php_binary
     * @return string
     */
    private function getConfDPath(string $php_binary): string
    {
        $output = shell_exec(escapeshellarg($php_binary) . ' --ini | grep "Scan for additional .ini files in"');
        if (preg_match('/:\s*(.+)$/', $output, $matches)) {
            return trim($matches[1]);
        }
        return '/var/packages/PHP8328/target/etc/conf.d';
    }

    /**
     * Get extension directory path
     *
     * @param string $php_binary
     * @return string
     */
    private function getExtensionDir(string $php_binary): string
    {
        $output = shell_exec(escapeshellarg($php_binary) . ' -r "echo ini_get(\'extension_dir\');"');
        return trim($output ?: '');
    }

    /**
     * Get INI configuration value
     *
     * @param string $php_binary
     * @param string $key
     * @return string
     */
    private function getIniValue(string $php_binary, string $key): string
    {
        $output = shell_exec(escapeshellarg($php_binary) . ' -r "echo ini_get(' . escapeshellarg($key) . ');"');
        return trim($output ?: '');
    }

    /**
     * Get PHP version
     * @return string
     */
    public function getVersion(): string
    {
        return $this->version;
    }

    /**
     * Get php.ini path
     * @return string
     */
    public function getIniPath(): string
    {
        return $this->ini_path;
    }

    /**
     * Get conf.d directory path
     * @return string
     */
    public function getConfDPath(): string
    {
        return $this->conf_d_path;
    }

    /**
     * Get extension directory
     * @return string
     */
    public function getExtensionDir(): string
    {
        return $this->extension_dir;
    }

    /**
     * Get memory limit
     * @return string
     */
    public function getMemoryLimit(): string
    {
        return $this->memory_limit;
    }

    /**
     * Get upload max filesize
     * @return string
     */
    public function getUploadMaxFilesize(): string
    {
        return $this->upload_max_filesize;
    }

    /**
     * Get post max size
     * @return string
     */
    public function getPostMaxSize(): string
    {
        return $this->post_max_size;
    }

    /**
     * Get max execution time
     * @return int
     */
    public function getMaxExecutionTime(): int
    {
        return $this->max_execution_time;
    }

    /**
     * Get timezone
     * @return string
     */
    public function getTimezone(): string
    {
        return $this->timezone;
    }

    /**
     * Get error reporting level
     * @return int
     */
    public function getErrorReporting(): int
    {
        return $this->error_reporting;
    }

    /**
     * Is display errors enabled?
     * @return bool
     */
    public function isDisplayErrors(): bool
    {
        return $this->display_errors;
    }

    /**
     * Get FPM socket path
     * @return string
     */
    public function getFpmSocket(): string
    {
        return $this->fpm_socket;
    }

    /**
     * Check if FPM socket exists and is accessible
     * @return bool
     */
    public function isFpmSocketAccessible(): bool
    {
        return file_exists($this->fpm_socket) && is_writable($this->fpm_socket);
    }

    /**
     * Convert configuration to array format (for API responses)
     *
     * @return array
     */
    public function toArray(): array
    {
        return [
            'version' => $this->version,
            'ini_path' => $this->ini_path,
            'conf_d_path' => $this->conf_d_path,
            'extension_dir' => $this->extension_dir,
            'memory_limit' => $this->memory_limit,
            'upload_max_filesize' => $this->upload_max_filesize,
            'post_max_size' => $this->post_max_size,
            'max_execution_time' => $this->max_execution_time,
            'timezone' => $this->timezone,
            'error_reporting' => $this->error_reporting,
            'display_errors' => $this->display_errors,
            'fpm_socket' => $this->fpm_socket,
            'fpm_socket_accessible' => $this->isFpmSocketAccessible()
        ];
    }

    /**
     * Get list of currently loaded extensions from PHP runtime
     *
     * @param string|null $php_binary
     * @return array Array of extension names
     */
    public static function getLoadedExtensions(?string $php_binary = null): array
    {
        $php_binary = $php_binary ?? '/var/packages/PHP8328/target/bin/php';
        $output = shell_exec(escapeshellarg($php_binary) . ' -m');

        if (empty($output)) {
            return [];
        }

        $lines = explode("\n", trim($output));
        $extensions = [];
        $in_list = false;

        foreach ($lines as $line) {
            $line = trim($line);
            if ($line === '[PHP Modules]') {
                $in_list = true;
                continue;
            }
            if ($line === '[Zend Modules]') {
                break;
            }
            if ($in_list && !empty($line)) {
                $extensions[] = $line;
            }
        }

        return $extensions;
    }
}
