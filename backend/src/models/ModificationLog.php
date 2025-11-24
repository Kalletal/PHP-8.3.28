<?php
/**
 * ModificationLog Model
 * Task T025
 *
 * Represents an audit log entry for extension modifications as defined in data-model.md
 *
 * @package PHP8328\Models
 */

namespace PHP8328\Models;

class ModificationLog
{
    /**
     * Unique log entry ID (UUID v4)
     * @var string
     */
    private string $id;

    /**
     * Timestamp of modification (ISO 8601 format)
     * @var string
     */
    private string $timestamp;

    /**
     * Action performed: enable, disable, install, uninstall
     * @var string
     */
    private string $action;

    /**
     * Extension name affected (e.g., "redis", "mysqli")
     * @var string
     */
    private string $extension_name;

    /**
     * DSM username who performed the action
     * @var string
     */
    private string $user;

    /**
     * Whether the action was successful
     * @var bool
     */
    private bool $success;

    /**
     * Error message if action failed, null otherwise
     * @var string|null
     */
    private ?string $error_message;

    /**
     * Valid actions for audit log
     */
    private const VALID_ACTIONS = ['enable', 'disable', 'install', 'uninstall'];

    /**
     * Constructor
     *
     * @param array $data Log entry data
     * @throws \InvalidArgumentException if validation fails
     */
    public function __construct(array $data)
    {
        $this->validateAndSet($data);
    }

    /**
     * Validate and set log entry properties
     *
     * @param array $data Log entry data
     * @throws \InvalidArgumentException if validation fails
     */
    private function validateAndSet(array $data): void
    {
        // Generate ID if not provided
        $this->id = $data['id'] ?? $this->generateUuid();

        // Set timestamp (current time if not provided)
        $this->timestamp = $data['timestamp'] ?? date('c'); // ISO 8601

        // Validate action
        if (empty($data['action']) || !in_array($data['action'], self::VALID_ACTIONS)) {
            throw new \InvalidArgumentException('Invalid action. Must be one of: ' . implode(', ', self::VALID_ACTIONS));
        }
        $this->action = $data['action'];

        // Validate extension name
        if (empty($data['extension_name'])) {
            throw new \InvalidArgumentException('Extension name is required');
        }
        $this->extension_name = $data['extension_name'];

        // Validate user
        if (empty($data['user'])) {
            throw new \InvalidArgumentException('User is required');
        }
        $this->user = $data['user'];

        $this->success = (bool)($data['success'] ?? false);
        $this->error_message = $data['error_message'] ?? null;
    }

    /**
     * Generate UUID v4
     *
     * @return string
     */
    private function generateUuid(): string
    {
        $data = random_bytes(16);
        $data[6] = chr(ord($data[6]) & 0x0f | 0x40); // Version 4
        $data[8] = chr(ord($data[8]) & 0x3f | 0x80); // Variant 10

        return vsprintf('%s%s-%s-%s-%s-%s%s%s', str_split(bin2hex($data), 4));
    }

    /**
     * Get log entry ID
     * @return string
     */
    public function getId(): string
    {
        return $this->id;
    }

    /**
     * Get timestamp
     * @return string
     */
    public function getTimestamp(): string
    {
        return $this->timestamp;
    }

    /**
     * Get action
     * @return string
     */
    public function getAction(): string
    {
        return $this->action;
    }

    /**
     * Get extension name
     * @return string
     */
    public function getExtensionName(): string
    {
        return $this->extension_name;
    }

    /**
     * Get user
     * @return string
     */
    public function getUser(): string
    {
        return $this->user;
    }

    /**
     * Was the action successful?
     * @return bool
     */
    public function isSuccess(): bool
    {
        return $this->success;
    }

    /**
     * Get error message
     * @return string|null
     */
    public function getErrorMessage(): ?string
    {
        return $this->error_message;
    }

    /**
     * Convert log entry to array format (for JSON storage)
     *
     * @return array
     */
    public function toArray(): array
    {
        return [
            'id' => $this->id,
            'timestamp' => $this->timestamp,
            'action' => $this->action,
            'extension_name' => $this->extension_name,
            'user' => $this->user,
            'success' => $this->success,
            'error_message' => $this->error_message
        ];
    }

    /**
     * Create ModificationLog from array (for JSON deserialization)
     *
     * @param array $data
     * @return self
     */
    public static function fromArray(array $data): self
    {
        return new self($data);
    }

    /**
     * Create a new log entry for enabling an extension
     *
     * @param string $extension_name
     * @param string $user
     * @param bool $success
     * @param string|null $error_message
     * @return self
     */
    public static function createEnableLog(
        string $extension_name,
        string $user,
        bool $success = true,
        ?string $error_message = null
    ): self {
        return new self([
            'action' => 'enable',
            'extension_name' => $extension_name,
            'user' => $user,
            'success' => $success,
            'error_message' => $error_message
        ]);
    }

    /**
     * Create a new log entry for disabling an extension
     *
     * @param string $extension_name
     * @param string $user
     * @param bool $success
     * @param string|null $error_message
     * @return self
     */
    public static function createDisableLog(
        string $extension_name,
        string $user,
        bool $success = true,
        ?string $error_message = null
    ): self {
        return new self([
            'action' => 'disable',
            'extension_name' => $extension_name,
            'user' => $user,
            'success' => $success,
            'error_message' => $error_message
        ]);
    }

    /**
     * Create a new log entry for installing an extension
     *
     * @param string $extension_name
     * @param string $user
     * @param bool $success
     * @param string|null $error_message
     * @return self
     */
    public static function createInstallLog(
        string $extension_name,
        string $user,
        bool $success = true,
        ?string $error_message = null
    ): self {
        return new self([
            'action' => 'install',
            'extension_name' => $extension_name,
            'user' => $user,
            'success' => $success,
            'error_message' => $error_message
        ]);
    }

    /**
     * Create a new log entry for uninstalling an extension
     *
     * @param string $extension_name
     * @param string $user
     * @param bool $success
     * @param string|null $error_message
     * @return self
     */
    public static function createUninstallLog(
        string $extension_name,
        string $user,
        bool $success = true,
        ?string $error_message = null
    ): self {
        return new self([
            'action' => 'uninstall',
            'extension_name' => $extension_name,
            'user' => $user,
            'success' => $success,
            'error_message' => $error_message
        ]);
    }

    /**
     * Format log entry as human-readable string
     *
     * @return string
     */
    public function format(): string
    {
        $timestamp = date('Y-m-d H:i:s', strtotime($this->timestamp));
        $status = $this->success ? 'SUCCESS' : 'FAILED';

        $message = sprintf(
            '[%s] %s - %s %s by %s',
            $timestamp,
            $status,
            strtoupper($this->action),
            $this->extension_name,
            $this->user
        );

        if (!$this->success && $this->error_message) {
            $message .= sprintf(' - Error: %s', $this->error_message);
        }

        return $message;
    }
}
