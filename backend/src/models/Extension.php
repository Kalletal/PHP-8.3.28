<?php
/**
 * Extension Model
 * Task T023
 *
 * Represents a PHP extension with validation rules as defined in data-model.md
 *
 * @package PHP8328\Models
 */

namespace PHP8328\Models;

class Extension
{
    /**
     * Extension name (e.g., "mysqli", "redis")
     * @var string
     */
    private string $name;

    /**
     * Display name for UI (e.g., "MySQLi", "Redis")
     * @var string
     */
    private string $display_name;

    /**
     * Brief description of extension functionality
     * @var string
     */
    private string $description;

    /**
     * Extension category: core, database, cache, image, web, crypto, utility, dev
     * @var string
     */
    private string $category;

    /**
     * Installation priority: essential (1-35), recommended (36-85), optional (86-120)
     * @var int
     */
    private int $priority;

    /**
     * Current enabled status
     * @var bool
     */
    private bool $enabled;

    /**
     * Whether extension is a core extension (cannot be disabled)
     * @var bool
     */
    private bool $is_core;

    /**
     * Path to .so file (e.g., "/var/packages/PHP8328/target/lib/php/extensions/mysqli.so")
     * @var string
     */
    private string $so_path;

    /**
     * Array of required system libraries (e.g., ["libmysqlclient.so.21"])
     * @var array
     */
    private array $dependencies;

    /**
     * Whether all dependencies are satisfied
     * @var bool
     */
    private bool $dependencies_met;

    /**
     * Extension version
     * @var string
     */
    private string $version;

    /**
     * Valid categories for extensions
     */
    private const VALID_CATEGORIES = [
        'core', 'database', 'cache', 'image', 'web', 'crypto', 'utility', 'dev'
    ];

    /**
     * Constructor
     *
     * @param array $data Extension data
     * @throws \InvalidArgumentException if validation fails
     */
    public function __construct(array $data)
    {
        $this->validateAndSet($data);
    }

    /**
     * Validate and set extension properties
     *
     * @param array $data Extension data
     * @throws \InvalidArgumentException if validation fails
     */
    private function validateAndSet(array $data): void
    {
        // Required fields
        if (empty($data['name'])) {
            throw new \InvalidArgumentException('Extension name is required');
        }
        if (!preg_match('/^[a-z0-9_]+$/', $data['name'])) {
            throw new \InvalidArgumentException('Extension name must contain only lowercase letters, numbers, and underscores');
        }
        $this->name = $data['name'];

        $this->display_name = $data['display_name'] ?? ucfirst($this->name);

        if (empty($data['description'])) {
            throw new \InvalidArgumentException('Extension description is required');
        }
        $this->description = $data['description'];

        if (empty($data['category']) || !in_array($data['category'], self::VALID_CATEGORIES)) {
            throw new \InvalidArgumentException('Invalid extension category. Must be one of: ' . implode(', ', self::VALID_CATEGORIES));
        }
        $this->category = $data['category'];

        if (!isset($data['priority']) || !is_int($data['priority']) || $data['priority'] < 1 || $data['priority'] > 120) {
            throw new \InvalidArgumentException('Priority must be an integer between 1 and 120');
        }
        $this->priority = $data['priority'];

        $this->enabled = (bool)($data['enabled'] ?? false);
        $this->is_core = (bool)($data['is_core'] ?? false);

        if (empty($data['so_path'])) {
            throw new \InvalidArgumentException('Extension .so path is required');
        }
        $this->so_path = $data['so_path'];

        $this->dependencies = $data['dependencies'] ?? [];
        $this->dependencies_met = (bool)($data['dependencies_met'] ?? true);
        $this->version = $data['version'] ?? 'unknown';
    }

    /**
     * Get extension name
     * @return string
     */
    public function getName(): string
    {
        return $this->name;
    }

    /**
     * Get display name
     * @return string
     */
    public function getDisplayName(): string
    {
        return $this->display_name;
    }

    /**
     * Get description
     * @return string
     */
    public function getDescription(): string
    {
        return $this->description;
    }

    /**
     * Get category
     * @return string
     */
    public function getCategory(): string
    {
        return $this->category;
    }

    /**
     * Get priority
     * @return int
     */
    public function getPriority(): int
    {
        return $this->priority;
    }

    /**
     * Check if extension is enabled
     * @return bool
     */
    public function isEnabled(): bool
    {
        return $this->enabled;
    }

    /**
     * Set enabled status
     * @param bool $enabled
     */
    public function setEnabled(bool $enabled): void
    {
        if ($this->is_core && !$enabled) {
            throw new \RuntimeException('Cannot disable core extension: ' . $this->name);
        }
        $this->enabled = $enabled;
    }

    /**
     * Check if extension is a core extension
     * @return bool
     */
    public function isCore(): bool
    {
        return $this->is_core;
    }

    /**
     * Get .so file path
     * @return string
     */
    public function getSoPath(): string
    {
        return $this->so_path;
    }

    /**
     * Get dependencies
     * @return array
     */
    public function getDependencies(): array
    {
        return $this->dependencies;
    }

    /**
     * Check if dependencies are met
     * @return bool
     */
    public function areDependenciesMet(): bool
    {
        return $this->dependencies_met;
    }

    /**
     * Set dependencies met status
     * @param bool $met
     */
    public function setDependenciesMet(bool $met): void
    {
        $this->dependencies_met = $met;
    }

    /**
     * Get extension version
     * @return string
     */
    public function getVersion(): string
    {
        return $this->version;
    }

    /**
     * Check if extension should be visible in UI (per FR-022)
     * Extensions with unmet dependencies should be hidden
     *
     * @return bool
     */
    public function isVisible(): bool
    {
        return $this->dependencies_met;
    }

    /**
     * Convert extension to array format (for JSON storage)
     *
     * @return array
     */
    public function toArray(): array
    {
        return [
            'name' => $this->name,
            'display_name' => $this->display_name,
            'description' => $this->description,
            'category' => $this->category,
            'priority' => $this->priority,
            'enabled' => $this->enabled,
            'is_core' => $this->is_core,
            'so_path' => $this->so_path,
            'dependencies' => $this->dependencies,
            'dependencies_met' => $this->dependencies_met,
            'version' => $this->version
        ];
    }

    /**
     * Create Extension from array (for JSON deserialization)
     *
     * @param array $data
     * @return self
     */
    public static function fromArray(array $data): self
    {
        return new self($data);
    }

    /**
     * Check if extension .so file exists on filesystem
     *
     * @return bool
     */
    public function soFileExists(): bool
    {
        return file_exists($this->so_path);
    }

    /**
     * Get INI filename for this extension
     * Extensions are loaded via /etc/conf.d/20-{name}.ini
     *
     * @return string
     */
    public function getIniFilename(): string
    {
        return sprintf('20-%s.ini', $this->name);
    }

    /**
     * Generate INI file content for this extension
     *
     * @return string
     */
    public function generateIniContent(): string
    {
        return sprintf("; Enable %s extension\nextension=%s\n", $this->display_name, $this->name);
    }
}
