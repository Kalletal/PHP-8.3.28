<?php
/**
 * DependencyChecker Service
 * Task T026
 *
 * Verifies system library dependencies for PHP extensions using ldd
 * Implements FR-022: Hide extensions with missing dependencies from UI
 *
 * @package PHP8328\Services
 */

namespace PHP8328\Services;

class DependencyChecker
{
    /**
     * System library search paths
     * @var array
     */
    private array $library_paths;

    /**
     * Cache of dependency check results
     * @var array
     */
    private array $check_cache = [];

    /**
     * Constructor
     *
     * @param array|null $library_paths Custom library paths (defaults to standard paths)
     */
    public function __construct(?array $library_paths = null)
    {
        $this->library_paths = $library_paths ?? $this->getDefaultLibraryPaths();
    }

    /**
     * Get default system library search paths
     *
     * @return array
     */
    private function getDefaultLibraryPaths(): array
    {
        return [
            '/usr/lib',
            '/usr/lib64',
            '/usr/local/lib',
            '/lib',
            '/lib64',
            '/var/packages/PHP8328/target/lib'
        ];
    }

    /**
     * Check if all dependencies are satisfied for a .so file
     *
     * @param string $so_path Path to .so file
     * @return bool True if all dependencies are met
     */
    public function areDependenciesMet(string $so_path): bool
    {
        // Check cache first
        if (isset($this->check_cache[$so_path])) {
            return $this->check_cache[$so_path];
        }

        // Verify .so file exists
        if (!file_exists($so_path)) {
            $this->check_cache[$so_path] = false;
            return false;
        }

        // Get missing dependencies
        $missing = $this->getMissingDependencies($so_path);

        $result = empty($missing);
        $this->check_cache[$so_path] = $result;

        return $result;
    }

    /**
     * Get list of missing dependencies for a .so file
     *
     * @param string $so_path Path to .so file
     * @return array Array of missing library names
     */
    public function getMissingDependencies(string $so_path): array
    {
        if (!file_exists($so_path)) {
            return ['Extension file not found'];
        }

        // Run ldd to check dependencies
        $output = shell_exec('ldd ' . escapeshellarg($so_path) . ' 2>&1');

        if (empty($output)) {
            return ['Unable to check dependencies'];
        }

        $missing = [];
        $lines = explode("\n", $output);

        foreach ($lines as $line) {
            $line = trim($line);

            // Check for "not found" libraries
            if (preg_match('/(\S+)\s+=>\s+not found/', $line, $matches)) {
                $missing[] = $matches[1];
            }

            // Check for other error patterns
            if (strpos($line, 'error') !== false || strpos($line, 'cannot') !== false) {
                $missing[] = $line;
            }
        }

        return $missing;
    }

    /**
     * Get all dependencies (resolved and missing) for a .so file
     *
     * @param string $so_path Path to .so file
     * @return array Array with 'resolved' and 'missing' keys
     */
    public function getAllDependencies(string $so_path): array
    {
        if (!file_exists($so_path)) {
            return [
                'resolved' => [],
                'missing' => ['Extension file not found']
            ];
        }

        $output = shell_exec('ldd ' . escapeshellarg($so_path) . ' 2>&1');

        if (empty($output)) {
            return [
                'resolved' => [],
                'missing' => ['Unable to check dependencies']
            ];
        }

        $resolved = [];
        $missing = [];
        $lines = explode("\n", $output);

        foreach ($lines as $line) {
            $line = trim($line);

            if (empty($line)) {
                continue;
            }

            // Match: libname.so => /path/to/libname.so (0xaddress)
            if (preg_match('/(\S+)\s+=>\s+(\S+)\s+\(0x[0-9a-f]+\)/', $line, $matches)) {
                $resolved[] = [
                    'name' => $matches[1],
                    'path' => $matches[2]
                ];
                continue;
            }

            // Match: libname.so => not found
            if (preg_match('/(\S+)\s+=>\s+not found/', $line, $matches)) {
                $missing[] = $matches[1];
                continue;
            }

            // Match: /path/to/lib.so (0xaddress) - statically linked
            if (preg_match('/^\s*(\S+)\s+\(0x[0-9a-f]+\)/', $line, $matches)) {
                $resolved[] = [
                    'name' => basename($matches[1]),
                    'path' => $matches[1]
                ];
            }
        }

        return [
            'resolved' => $resolved,
            'missing' => $missing
        ];
    }

    /**
     * Check if a specific library is available on the system
     *
     * @param string $library_name Library name (e.g., "libmysqlclient.so.21")
     * @return bool
     */
    public function isLibraryAvailable(string $library_name): bool
    {
        foreach ($this->library_paths as $path) {
            $full_path = $path . '/' . $library_name;
            if (file_exists($full_path)) {
                return true;
            }

            // Also check with glob for version suffixes
            $glob_pattern = $path . '/' . $library_name . '*';
            $matches = glob($glob_pattern);
            if (!empty($matches)) {
                return true;
            }
        }

        return false;
    }

    /**
     * Find library path on the system
     *
     * @param string $library_name Library name
     * @return string|null Full path to library or null if not found
     */
    public function findLibraryPath(string $library_name): ?string
    {
        foreach ($this->library_paths as $path) {
            $full_path = $path . '/' . $library_name;
            if (file_exists($full_path)) {
                return $full_path;
            }

            // Also check with glob for version suffixes
            $glob_pattern = $path . '/' . $library_name . '*';
            $matches = glob($glob_pattern);
            if (!empty($matches)) {
                return $matches[0];
            }
        }

        return null;
    }

    /**
     * Batch check dependencies for multiple .so files
     *
     * @param array $so_paths Array of .so file paths
     * @return array Associative array: path => dependencies_met (bool)
     */
    public function batchCheck(array $so_paths): array
    {
        $results = [];

        foreach ($so_paths as $so_path) {
            $results[$so_path] = $this->areDependenciesMet($so_path);
        }

        return $results;
    }

    /**
     * Clear dependency check cache
     */
    public function clearCache(): void
    {
        $this->check_cache = [];
    }

    /**
     * Get dependency check cache
     *
     * @return array
     */
    public function getCache(): array
    {
        return $this->check_cache;
    }

    /**
     * Generate dependency report for an extension
     *
     * @param string $extension_name Extension name
     * @param string $so_path Path to .so file
     * @return array Detailed dependency report
     */
    public function generateReport(string $extension_name, string $so_path): array
    {
        $deps = $this->getAllDependencies($so_path);

        return [
            'extension' => $extension_name,
            'so_path' => $so_path,
            'file_exists' => file_exists($so_path),
            'dependencies_met' => empty($deps['missing']),
            'resolved_count' => count($deps['resolved']),
            'missing_count' => count($deps['missing']),
            'resolved' => $deps['resolved'],
            'missing' => $deps['missing']
        ];
    }

    /**
     * Verify system has required libraries for PHP compilation
     *
     * @return array List of missing required libraries
     */
    public function checkSystemRequirements(): array
    {
        $required_libraries = [
            'libc.so.6',
            'libm.so.6',
            'libdl.so.2',
            'libpthread.so.0',
            'libxml2.so.2',
            'libssl.so.3',
            'libcrypto.so.3'
        ];

        $missing = [];

        foreach ($required_libraries as $library) {
            if (!$this->isLibraryAvailable($library)) {
                $missing[] = $library;
            }
        }

        return $missing;
    }
}
