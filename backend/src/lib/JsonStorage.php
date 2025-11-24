<?php
/**
 * JsonStorage Library
 * Task T027
 *
 * Handles reading and writing JSON data files for extensions.json, config.json, and logs.json
 * Implements atomic writes with backup/restore for safety
 *
 * @package PHP8328\Lib
 */

namespace PHP8328\Lib;

class JsonStorage
{
    /**
     * Base storage directory
     * @var string
     */
    private string $storage_dir;

    /**
     * Backup directory for atomic writes
     * @var string
     */
    private string $backup_dir;

    /**
     * Constructor
     *
     * @param string|null $storage_dir Custom storage directory (defaults to package data directory)
     */
    public function __construct(?string $storage_dir = null)
    {
        $this->storage_dir = $storage_dir ?? '/var/packages/PHP8328/var/data';
        $this->backup_dir = $this->storage_dir . '/backups';

        // Ensure directories exist
        if (!is_dir($this->storage_dir)) {
            mkdir($this->storage_dir, 0755, true);
        }
        if (!is_dir($this->backup_dir)) {
            mkdir($this->backup_dir, 0755, true);
        }
    }

    /**
     * Read JSON file and return decoded data
     *
     * @param string $filename Filename without path (e.g., "extensions.json")
     * @return array Decoded JSON data
     * @throws \RuntimeException if file doesn't exist or JSON is invalid
     */
    public function read(string $filename): array
    {
        $filepath = $this->getFilePath($filename);

        if (!file_exists($filepath)) {
            throw new \RuntimeException("JSON file not found: {$filename}");
        }

        $content = file_get_contents($filepath);
        if ($content === false) {
            throw new \RuntimeException("Failed to read JSON file: {$filename}");
        }

        $data = json_decode($content, true);
        if (json_last_error() !== JSON_ERROR_NONE) {
            throw new \RuntimeException("Invalid JSON in {$filename}: " . json_last_error_msg());
        }

        return $data;
    }

    /**
     * Write data to JSON file atomically with backup
     *
     * @param string $filename Filename without path (e.g., "extensions.json")
     * @param array $data Data to encode and write
     * @return bool True on success
     * @throws \RuntimeException if write fails
     */
    public function write(string $filename, array $data): bool
    {
        $filepath = $this->getFilePath($filename);
        $backup_path = null;

        // Create backup if file exists
        if (file_exists($filepath)) {
            $backup_path = $this->createBackup($filename);
        }

        // Encode JSON with pretty print
        $json = json_encode($data, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES);
        if ($json === false) {
            throw new \RuntimeException("Failed to encode JSON: " . json_last_error_msg());
        }

        // Write to temporary file first (atomic write)
        $temp_file = $filepath . '.tmp';
        $bytes = file_put_contents($temp_file, $json, LOCK_EX);

        if ($bytes === false) {
            // Restore from backup if write failed
            if ($backup_path) {
                $this->restoreBackup($filename, $backup_path);
            }
            throw new \RuntimeException("Failed to write JSON file: {$filename}");
        }

        // Atomic rename
        if (!rename($temp_file, $filepath)) {
            // Restore from backup if rename failed
            if ($backup_path) {
                $this->restoreBackup($filename, $backup_path);
            }
            throw new \RuntimeException("Failed to rename temporary file for: {$filename}");
        }

        // Set permissions
        chmod($filepath, 0644);

        return true;
    }

    /**
     * Check if JSON file exists
     *
     * @param string $filename Filename without path
     * @return bool
     */
    public function exists(string $filename): bool
    {
        return file_exists($this->getFilePath($filename));
    }

    /**
     * Initialize JSON file with default data if it doesn't exist
     *
     * @param string $filename Filename without path
     * @param array $default_data Default data structure
     * @return bool True if file was created, false if already exists
     */
    public function initializeIfNotExists(string $filename, array $default_data): bool
    {
        if ($this->exists($filename)) {
            return false;
        }

        $this->write($filename, $default_data);
        return true;
    }

    /**
     * Append entry to JSON array file
     *
     * @param string $filename Filename without path
     * @param array $entry Entry to append
     * @param int $max_entries Maximum entries to keep (oldest are removed)
     * @return bool
     */
    public function append(string $filename, array $entry, int $max_entries = 1000): bool
    {
        $data = $this->exists($filename) ? $this->read($filename) : [];

        // Ensure data is an array
        if (!is_array($data)) {
            $data = [];
        }

        // Append entry
        $data[] = $entry;

        // Trim to max entries (keep most recent)
        if (count($data) > $max_entries) {
            $data = array_slice($data, -$max_entries);
        }

        return $this->write($filename, $data);
    }

    /**
     * Get full file path
     *
     * @param string $filename
     * @return string
     */
    private function getFilePath(string $filename): string
    {
        // Security: prevent directory traversal
        $filename = basename($filename);
        return $this->storage_dir . '/' . $filename;
    }

    /**
     * Create backup of existing file
     *
     * @param string $filename
     * @return string Backup file path
     */
    private function createBackup(string $filename): string
    {
        $filepath = $this->getFilePath($filename);
        $timestamp = date('Y-m-d_His');
        $backup_path = $this->backup_dir . '/' . $filename . '.' . $timestamp . '.bak';

        if (!copy($filepath, $backup_path)) {
            throw new \RuntimeException("Failed to create backup for: {$filename}");
        }

        // Keep only last 10 backups
        $this->cleanOldBackups($filename, 10);

        return $backup_path;
    }

    /**
     * Restore file from backup
     *
     * @param string $filename
     * @param string $backup_path
     * @return bool
     */
    private function restoreBackup(string $filename, string $backup_path): bool
    {
        $filepath = $this->getFilePath($filename);

        if (!copy($backup_path, $filepath)) {
            throw new \RuntimeException("Failed to restore backup for: {$filename}");
        }

        return true;
    }

    /**
     * Clean old backup files, keeping only the most recent N
     *
     * @param string $filename
     * @param int $keep_count
     */
    private function cleanOldBackups(string $filename, int $keep_count): void
    {
        $pattern = $this->backup_dir . '/' . basename($filename) . '.*.bak';
        $backups = glob($pattern);

        if (!$backups || count($backups) <= $keep_count) {
            return;
        }

        // Sort by modification time (oldest first)
        usort($backups, function ($a, $b) {
            return filemtime($a) <=> filemtime($b);
        });

        // Remove oldest backups
        $to_remove = array_slice($backups, 0, count($backups) - $keep_count);
        foreach ($to_remove as $backup) {
            @unlink($backup);
        }
    }

    /**
     * Get list of all backup files for a given filename
     *
     * @param string $filename
     * @return array Array of backup file paths
     */
    public function getBackups(string $filename): array
    {
        $pattern = $this->backup_dir . '/' . basename($filename) . '.*.bak';
        $backups = glob($pattern);

        if (!$backups) {
            return [];
        }

        // Sort by modification time (newest first)
        usort($backups, function ($a, $b) {
            return filemtime($b) <=> filemtime($a);
        });

        return $backups;
    }

    /**
     * Get storage directory path
     *
     * @return string
     */
    public function getStorageDir(): string
    {
        return $this->storage_dir;
    }

    /**
     * Get backup directory path
     *
     * @return string
     */
    public function getBackupDir(): string
    {
        return $this->backup_dir;
    }
}
