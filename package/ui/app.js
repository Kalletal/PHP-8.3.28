// PHP 8.3.28 Extension Manager - Frontend Application

let extensions = {};
let originalState = {};
let currentCategory = 'all';

const PRESETS = {
    minimal: ["opcache", "pdo", "pdo_mysql", "mysqli", "mbstring", "curl", "openssl", "session", "filter", "ctype", "tokenizer"],
    standard: ["opcache", "pdo", "pdo_mysql", "mysqli", "mbstring", "curl", "openssl", "session", "filter", "ctype", "tokenizer", "xml", "dom", "simplexml", "xmlreader", "xmlwriter", "zip", "zlib", "bz2", "phar", "gd", "exif", "bcmath", "gettext", "intl", "sodium", "sockets", "posix", "pcntl", "fileinfo", "iconv"],
    full: [] // All extensions
};

const CATEGORIES = {
    cache: ["opcache", "apcu", "redis", "memcache", "yac"],
    database: ["pdo", "pdo_mysql", "pdo_sqlite", "mysqli", "sqlite3"],
    debug: ["xdebug", "xhprof", "pcov", "spx", "excimer", "vld", "uopz"]
};

async function loadExtensions() {
    try {
        const response = await fetch('api.cgi?action=list');
        if (!response.ok) throw new Error('API not available');
        const data = await response.json();

        if (data.success) {
            extensions = data.extensions;
            originalState = JSON.parse(JSON.stringify(extensions));
            document.getElementById('phpVersion').textContent = 'PHP ' + data.version;
            renderExtensions();
            updateStats();
            document.getElementById('statusBar').className = 'status-bar';
            document.getElementById('statusText').textContent = 'Extensions loaded successfully';
        } else {
            throw new Error(data.error || 'Failed to load');
        }
    } catch (error) {
        console.log('API error, loading from config:', error.message);
        loadFromConfig();
    }
}

async function loadFromConfig() {
    // Try to load from extensions.json or use demo data
    try {
        const response = await fetch('extensions.json');
        if (response.ok) {
            const data = await response.json();
            extensions = {};
            if (Array.isArray(data)) {
                data.forEach(ext => {
                    extensions[ext.name] = ext.enabled || false;
                });
            } else if (data.extensions) {
                data.extensions.forEach(ext => {
                    extensions[ext.name] = ext.enabled || false;
                });
            }
        } else {
            throw new Error('Config not found');
        }
    } catch (e) {
        // Load demo data
        loadDemoData();
    }

    originalState = JSON.parse(JSON.stringify(extensions));
    document.getElementById('phpVersion').textContent = 'PHP 8.3.28';
    renderExtensions();
    updateStats();
    document.getElementById('statusBar').className = 'status-bar';
    document.getElementById('statusText').textContent = 'Loaded from configuration';
}

function loadDemoData() {
    const demoExtensions = [
        "opcache", "apcu", "redis", "memcache", "pdo", "pdo_mysql", "pdo_sqlite", "mysqli", "sqlite3",
        "mbstring", "curl", "openssl", "session", "filter", "ctype", "tokenizer", "xml", "dom",
        "simplexml", "xmlreader", "xmlwriter", "zip", "zlib", "bz2", "phar", "gd", "exif",
        "bcmath", "gettext", "intl", "sodium", "sockets", "posix", "pcntl", "fileinfo", "iconv",
        "xdebug", "xhprof", "pcov", "swoole", "event", "ev", "yaml", "igbinary", "msgpack",
        "ssh2", "inotify", "sync", "ds", "ast", "protobuf", "yac", "soap", "xmlrpc",
        "calendar", "ftp", "shmop", "sysvmsg", "sysvsem", "sysvshm", "zstd", "timezonedb",
        "trader", "quickhash", "bitset", "xlswriter", "mailparse", "maxminddb", "seaslog",
        "psr", "raphf", "yaf", "yaconf", "stomp", "runkit7", "xattr", "uploadprogress",
        "simdjson", "ion", "json_post", "apfd", "opentelemetry", "scoutapm", "spx", "excimer",
        "uopz", "vld", "svm", "jsonpath"
    ];

    extensions = {};
    demoExtensions.forEach(ext => {
        extensions[ext] = PRESETS.standard.includes(ext);
    });
}

function renderExtensions() {
    const grid = document.getElementById('extensionsGrid');
    const searchTerm = document.getElementById('searchBox').value.toLowerCase();

    let html = '';
    Object.keys(extensions).sort().forEach(ext => {
        const enabled = extensions[ext];

        // Filter by search
        if (searchTerm && !ext.toLowerCase().includes(searchTerm)) return;

        // Filter by category
        if (currentCategory === 'enabled' && !enabled) return;
        if (currentCategory === 'disabled' && enabled) return;
        if (CATEGORIES[currentCategory] && !CATEGORIES[currentCategory].includes(ext)) return;

        html += `
            <div class="extension-item">
                <input type="checkbox" id="ext_${ext}" ${enabled ? 'checked' : ''} onchange="toggleExtension('${ext}')">
                <label for="ext_${ext}">
                    <span class="extension-name">${ext}</span>
                </label>
            </div>
        `;
    });

    grid.innerHTML = html || '<p style="padding:20px;color:#666;">No extensions found matching criteria</p>';
}

function toggleExtension(ext) {
    extensions[ext] = !extensions[ext];
    updateStats();
}

function updateStats() {
    const enabled = Object.values(extensions).filter(v => v).length;
    const total = Object.keys(extensions).length;
    let changes = 0;

    Object.keys(extensions).forEach(ext => {
        if (extensions[ext] !== originalState[ext]) changes++;
    });

    document.getElementById('enabledCount').textContent = enabled;
    document.getElementById('totalCount').textContent = total;
    document.getElementById('changesCount').textContent = changes;
    document.getElementById('applyBtn').disabled = changes === 0;
}

function filterExtensions() {
    renderExtensions();
}

function filterByCategory(category, btn) {
    currentCategory = category;
    document.querySelectorAll('.category-tab').forEach(tab => tab.classList.remove('active'));
    if (btn) btn.classList.add('active');
    renderExtensions();
}

function applyPreset(preset) {
    if (preset === 'full') {
        Object.keys(extensions).forEach(ext => extensions[ext] = true);
    } else {
        const presetList = PRESETS[preset];
        Object.keys(extensions).forEach(ext => {
            extensions[ext] = presetList.includes(ext);
        });
    }
    renderExtensions();
    updateStats();
}

function selectAll() {
    Object.keys(extensions).forEach(ext => extensions[ext] = true);
    renderExtensions();
    updateStats();
}

function deselectAll() {
    Object.keys(extensions).forEach(ext => extensions[ext] = false);
    renderExtensions();
    updateStats();
}

function refreshExtensions() {
    document.getElementById('statusBar').className = 'status-bar loading';
    document.getElementById('statusText').textContent = 'Refreshing...';
    loadExtensions();
}

async function applyChanges() {
    const btn = document.getElementById('applyBtn');
    btn.disabled = true;
    btn.textContent = 'Applying...';

    document.getElementById('statusBar').className = 'status-bar loading';
    document.getElementById('statusText').textContent = 'Applying changes...';

    try {
        const response = await fetch('api.cgi?action=update', {
            method: 'POST',
            headers: {'Content-Type': 'application/json'},
            body: JSON.stringify({extensions: extensions})
        });

        const data = await response.json();

        if (data.success) {
            originalState = JSON.parse(JSON.stringify(extensions));
            showMessage('Changes applied successfully! Service restarted.', 'success');
            document.getElementById('statusBar').className = 'status-bar';
            document.getElementById('statusText').textContent = 'Changes applied';
        } else {
            throw new Error(data.error || 'Failed to apply');
        }
    } catch (error) {
        showMessage('Error: ' + error.message + ' (API may not be available)', 'error');
        document.getElementById('statusBar').className = 'status-bar error';
        document.getElementById('statusText').textContent = 'Error applying changes';
    }

    btn.disabled = false;
    btn.textContent = 'Apply Changes';
    updateStats();
}

function showMessage(text, type) {
    const msg = document.getElementById('message');
    msg.textContent = text;
    msg.className = type;
    setTimeout(() => { msg.className = ''; }, 5000);
}

// Load on page load
document.addEventListener('DOMContentLoaded', loadExtensions);
