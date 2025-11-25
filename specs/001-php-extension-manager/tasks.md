# Implementation Tasks: PHP 8.3.28 Extension Manager for Synology NAS

**Feature**: 001-php-extension-manager
**Branch**: `001-php-extension-manager`
**Created**: 2025-11-24

## Overview

This document provides a complete, dependency-ordered task breakdown for implementing the PHP 8.3.28 Extension Manager for Synology DS920+ (Geminilake, DSM 7.2.2). Tasks are organized by user story to enable independent, incremental delivery.

**Total Tasks**: 87
**Estimated MVP**: User Story 1 (Installation) - 32 tasks

---

## Task Summary by Phase

| Phase | User Story | Priority | Task Count | Can Start After |
|-------|------------|----------|------------|-----------------|
| Phase 1 | Setup | N/A | 15 | None |
| Phase 2 | Foundational | N/A | 12 | Phase 1 |
| Phase 3 | US1: Installation | P1 | 17 | Phase 2 |
| Phase 4 | US2: UI Management | P1 | 14 | Phase 2 |
| Phase 5 | US3: Dynamic Enable/Disable | P1 | 12 | US2 |
| Phase 6 | US4: Web Station Integration | P2 | 10 | Phase 2 |
| Phase 7 | US5: Search & Filtering | P3 | 7 | US2 |
| Phase 8 | Polish & Cross-Cutting | N/A | 10 | All US |

---

## Implementation Strategy

### MVP Scope (Minimal Viable Product)
**User Story 1 only** - Installation with extension selection (Phase 1 + 2 + 3)
- Provides core value: PHP 8.3.28 with selectable extensions
- Independently testable via phpinfo()
- Estimated: 44 tasks

### Incremental Delivery Plan
1. **Week 1-2**: MVP (US1) - Installation workflow
2. **Week 3**: US2 - Post-installation UI
3. **Week 4**: US3 - Dynamic toggling
4. **Week 5**: US4 - Web Station integration
5. **Week 6**: US5 + Polish

---

## Phase 1: Setup & Build Environment

**Goal**: Establish development environment and cross-compilation toolchain

### Environment Setup

- [ ] T001 SSH to build VM (gilles@10.64.0.251) and create project directory ~/php8.3-synology-build
- [ ] T002 Clone repository to build VM
- [ ] T003 [P] Download Synology Geminilake toolchain from https://archive.synology.com/download/ToolChain/toolchain/7.2-63134/geminilake-gcc1220_glibc236_x86_64-GPL.txz
- [ ] T004 Verify toolchain MD5 checksum (51f2a077e413974454db93e799e90388)
- [ ] T005 Extract toolchain to /usr/local/
- [ ] T006 [P] Download PHP 8.3.28 source from https://www.php.net/distributions/php-8.3.28.tar.xz
- [ ] T007 [P] Download dependency sources (libpng, libjpeg-turbo, freetype, libzip, ICU, ImageMagick) per research.md Section 2
- [ ] T008 Extract all source tarballs to build/downloads/

### Build Scripts

- [X] T009 Create build/configure-php.sh with cross-compilation flags from research.md
- [X] T010 [P] Create build/build-deps.sh to cross-compile dependency libraries
- [X] T011 [P] Create build/Makefile for parallel dependency compilation
- [X] T012 [P] Create build/build-pecl.sh for PECL extensions compilation
- [X] T013 Create build/package-spk.sh for SPK packaging automation
- [X] T014 Create build/.env with toolchain environment variables (CC, CXX, CFLAGS, LDFLAGS, etc.)
- [X] T015 Test toolchain by compiling simple hello-world C program

**Parallel Opportunities**: T003, T006, T007 can run simultaneously | T009-T012 can be written in parallel

---

## Phase 2: Foundational Components

**Goal**: Build shared infrastructure required by all user stories

### PHP Compilation

- [ ] T016 Cross-compile dependency libraries using build/build-deps.sh (libpng, libjpeg, freetype, libzip, ICU)
- [ ] T017 Configure PHP 8.3.28 with essential extensions using build/configure-php.sh
- [ ] T018 Compile PHP 8.3.28 (make -j)
- [ ] T019 Compile PECL extensions (redis, memcached, imagick, xdebug) using build/build-pecl.sh
- [ ] T020 Strip binaries to reduce size
- [ ] T021 Create staging directory and organize compiled binaries per plan.md structure

### Backend Foundation

- [X] T022 Create backend/composer.json with PHPUnit and PSR packages
- [X] T023 [P] Create backend/src/models/Extension.php with validation rules from data-model.md
- [X] T024 [P] Create backend/src/models/PhpConfig.php with readonly properties
- [X] T025 [P] Create backend/src/models/ModificationLog.php
- [X] T026 Create backend/src/services/DependencyChecker.php to verify system libraries via ldd
- [X] T027 Create backend/src/lib/JsonStorage.php for reading/writing extensions.json and config.json

**Parallel Opportunities**: T023-T025 can be implemented simultaneously

---

## Phase 3: User Story 1 - Installation with Extension Selection (Priority P1)

**Story Goal**: Administrator installs PHP 8.3.28 and selects extensions during installation wizard

**Independent Test**: Install SPK via Package Center, select 5 specific extensions, verify via phpinfo() that only those 5 are active

### SPK Package Structure

- [X] T028 [US1] Create package/INFO file with metadata (package="PHP8328", version="8.3.28-0001", displayname, arch="geminilake")
- [X] T029 [P] [US1] Create package/PACKAGE_ICON.PNG (64x64) and PACKAGE_ICON_256.PNG
- [X] T030 [P] [US1] Create package/LICENSE file (GPL or appropriate)
- [X] T031 [US1] Create package/conf/privilege with DSM 7 "run-as": "package" requirement
- [X] T032 [P] [US1] Create package/conf/protocol defining PHP-FPM socket
- [X] T033 [P] [US1] Create package/conf/resource with Web Station integration config

### Installation Wizard

- [X] T034 [US1] Create extension metadata JSON file with all 120 extensions (name, display_name, description, category, priority) based on research.md Section 2
- [X] T035 [US1] Create package/WIZARD_UIFILES/install_uifile with multiselect checkboxes for all extensions, grouped by category
- [X] T036 [US1] Add PHP configuration fields to wizard (memory_limit, upload_max_filesize) with default values

### Installation Scripts

- [X] T037 [US1] Create package/scripts/preinst to check port availability and disk space (>500MB)
- [X] T038 [US1] Create package/scripts/postinst to:
  - Create directories (/var/packages/PHP8328/var/logs, data, backups)
  - Generate php.ini from wizard values
  - Enable selected extensions by creating conf.d/*.ini files
  - Set permissions (chown http:http)
  - Initialize extensions.json and config.json
- [X] T039 [US1] Create package/scripts/start-stop-status for PHP-FPM service management (start, stop, status, restart)
- [X] T040 [P] [US1] Create package/scripts/preuninst for cleanup checks
- [X] T041 [P] [US1] Create package/scripts/postuninst to remove all package data

### PHP Configuration

- [X] T042 [US1] Create package/target/etc/php.ini template with secure defaults (embedded in postinst)
- [X] T043 [P] [US1] Create package/conf/php-fpm.conf with socket configuration (/run/php-fpm/php83-fpm.sock)
- [X] T044 [P] [US1] Create package/target/etc/conf.d/ directory structure for extension-specific INI files

**Parallel Opportunities**: T029-T030 (icons/license) | T032-T033 (conf files) | T040-T041 (uninstall scripts) | T043-T044 (PHP configs)

### Build & Test

- [ ] T045 [US1] Run build/package-spk.sh to create PHP8328-8.3.28-0001.spk
- [ ] T046 [US1] Upload SPK to test DS920+ NAS
- [ ] T047 [US1] Install SPK via Package Center, selecting 5 test extensions (mysqli, curl, gd, zip, mbstring)
- [ ] T048 [US1] Verify installation: /var/packages/PHP8328/target/bin/php -v shows PHP 8.3.28
- [ ] T049 [US1] Verify selected extensions are active: /var/packages/PHP8328/target/bin/php -m lists only selected extensions
- [ ] T050 [US1] Create test phpinfo() script, verify extensions match wizard selection
- [ ] T051 [US1] Verify service is running: ps aux | grep php-fpm | grep php83
- [ ] T052 [US1] Test uninstall: Verify clean removal, no leftover files

---

## Phase 4: User Story 2 - Post-Installation UI Management (Priority P1)

**Story Goal**: Administrator clicks "Open" button in Package Center to view extension status in pop-up interface

**Independent Test**: Click "Open" button, verify pop-up shows all extensions with correct enabled/disabled state matching phpinfo()

### Backend API

- [X] T053 [US2] Create backend/src/api/ExtensionController.php with GET /api/extensions endpoint
  - Implemented as package/ui/api.cgi (PHP CGI script)
- [ ] T054 [P] [US2] Create backend/src/services/ExtensionManager.php to load extensions.json and filter by availability
  - Partially implemented in api.cgi
- [ ] T055 [P] [US2] Implement DependencyChecker integration in ExtensionManager to hide extensions with missing system libraries (FR-022)
- [X] T056 [US2] Create backend/public/index.php as API entry point with routing to ExtensionController
  - Implemented as package/ui/api.cgi
- [ ] T057 [US2] Add CSRF token generation and validation to backend/src/lib/Security.php
- [ ] T058 [US2] Add DSM session validation to backend/src/lib/Auth.php (check admin privileges)

### Frontend UI

- [X] T059 [US2] Create frontend/src/index.html with DSM-style pop-up layout
  - Implemented as package/ui/index.html
- [X] T060 [P] [US2] Create frontend/src/css/styles.css matching Synology DSM UI guidelines
  - Implemented inline in index.html
- [X] T061 [US2] Create frontend/src/js/api-client.js to call GET /api/extensions
  - Implemented in package/ui/app.js
- [X] T062 [US2] Create frontend/src/js/app.js to:
  - Load extensions from API
  - Render extension list with checkboxes (enabled=checked, disabled=unchecked)
  - Group by category with collapsible sections
  - Display extension details (name, description, category, version)
  - Implemented as package/ui/app.js
- [ ] T063 [P] [US2] Create frontend/src/locales/en.json, fr.json, de.json, zh.json with i18n strings (FR-023)
- [ ] T064 [US2] Create frontend/src/js/i18n.js for language detection and translation

### Package Integration

- [X] T065 [US2] Update package/INFO with adminport="9083", adminurl="/index.html", dsmuidir="ui"
- [X] T066 [US2] Copy frontend/src/* to package/target/ui/ during SPK build
  - UI files are now in package/ui/ and included in package.tgz
- [ ] T067 [US2] Copy backend/* to package/target/api/ during SPK build
  - Backend API merged into ui/api.cgi

### Testing

- [ ] T068 [US2] Install updated SPK on NAS
- [ ] T069 [US2] Click "Open" button in Package Center, verify pop-up opens
- [ ] T070 [US2] Verify all extensions are listed with correct enabled/disabled state
- [ ] T071 [US2] Verify hidden extensions (missing dependencies) don't appear in list
- [ ] T072 [US2] Verify UI language matches DSM locale (test EN/FR/DE/ZH)

**Parallel Opportunities**: T054-T055 (backend services) | T060, T063-T064 (frontend styling/i18n)

---

## Phase 5: User Story 3 - Dynamic Extension Toggle (Priority P1)

**Story Goal**: Administrator enables/disables extensions via UI, service restarts automatically with rollback on failure

**Independent Test**: Disable active extension "mysqli", verify it disappears from phpinfo(); re-enable, verify it reappears

### Backend Services

- [ ] T073 [US3] Create backend/src/services/PhpService.php with restart(), stop(), start(), isRunning() methods
- [ ] T074 [US3] Implement config backup logic in backend/src/services/ConfigWriter.php (backup php.ini and conf.d/ before changes)
- [ ] T075 [US3] Implement rollback logic in ConfigWriter (restore backup if restart fails)
- [ ] T076 [US3] Create backend/src/services/ConfigWriter.php methods: enableExtension(), disableExtension() to write conf.d/*.ini files

### API Endpoints

- [ ] T077 [US3] Add POST /api/extensions/{name}/enable endpoint to ExtensionController
- [ ] T078 [P] [US3] Add POST /api/extensions/{name}/disable endpoint to ExtensionController
- [ ] T079 [US3] Add POST /api/service/restart endpoint to backend/src/api/ServiceController.php
- [ ] T080 [P] [US3] Add GET /api/service/status endpoint to ServiceController (return PID, uptime, memory)

### Frontend Actions

- [ ] T081 [US3] Add "Apply Changes" button to frontend UI
- [ ] T082 [US3] Implement checkbox change tracking in frontend/src/js/app.js (track enabled/disabled state changes)
- [ ] T083 [US3] Implement batch API call in api-client.js to POST /api/extensions/bulk with enabled/disabled arrays
- [ ] T084 [US3] Add progress spinner/loading indicator during service restart (FR-011)
- [ ] T085 [US3] Display success message after successful restart (FR-012)
- [ ] T086 [US3] Display error message + rollback notification on failure (FR-013, FR-014)

### Testing

- [ ] T087 [US3] Enable 3 disabled extensions via UI, click Apply, verify service restarts and extensions appear in phpinfo()
- [ ] T088 [US3] Disable 2 active extensions via UI, verify they disappear from phpinfo()
- [ ] T089 [US3] Test rollback: Manually corrupt php.ini after UI change, verify rollback restores previous state
- [ ] T090 [US3] Verify restart completes in <30 seconds (SC-002)

**Parallel Opportunities**: T077-T078 (enable/disable endpoints) | T079-T080 (service endpoints)

---

## Phase 6: User Story 4 - Web Station Integration (Priority P2)

**Story Goal**: PHP 8.3.28 appears in Web Station's PHP version dropdown, virtual hosts can use it

**Independent Test**: Create virtual host in Web Station selecting PHP 8.3, run phpinfo() on that host, verify version is 8.3.28 with active extensions

### Web Station Registration

- [ ] T091 [US4] Create package/target/misc/webservice_template.json with PHP backend profile (backend=12, socket path, extensions list)
- [ ] T092 [US4] Update package/scripts/postinst to copy webservice_template.json to /usr/syno/etc/packages/WebStation/backend.d/php83.json
- [ ] T093 [US4] Add Web Station restart to postinst: /usr/syno/bin/synopkgctl restart WebStation
- [ ] T094 [US4] Create package/target/etc/php-fpm.d/www.conf pool configuration with user=http, listen=/run/php-fpm/php83-fpm.sock

### Backend Integration

- [ ] T095 [US4] Create backend/src/lib/WebStationIntegration.php to read virtual hosts using Web Station's PHP profile
- [ ] T096 [US4] Add GET /api/virtualhosts endpoint to list sites using PHP 8.3 (read-only, informational)

### Testing

- [ ] T097 [US4] Install/upgrade SPK with Web Station integration
- [ ] T098 [US4] Open Web Station, create new virtual host
- [ ] T099 [US4] Verify "PHP 8.3" appears in PHP version dropdown
- [ ] T100 [US4] Select PHP 8.3 for virtual host, save
- [ ] T101 [US4] Create test site with phpinfo(), access via browser
- [ ] T102 [US4] Verify phpinfo() shows PHP 8.3.28 with enabled extensions
- [ ] T103 [US4] Verify multiple virtual hosts can coexist (some with PHP 8.3, some with DSM native PHP 7.4)

**Parallel Opportunities**: T095-T096 (backend endpoints can be developed while testing T097-T103)

---

## Phase 7: User Story 5 - Search & Filtering (Priority P3)

**Story Goal**: Administrator filters 100+ extensions by search term or category for easier navigation

**Independent Test**: Type "sql" in search box, verify only SQL-related extensions (mysqli, pdo_mysql, pgsql, sqlite3) are displayed

### Frontend Search

- [ ] T104 [US5] Add search input field to frontend/src/index.html header
- [ ] T105 [US5] Implement debounced search filter in frontend/src/js/app.js (300ms delay, filter by name or description)
- [ ] T106 [US5] Add category dropdown filter (Database, Caching, Graphics, Security, etc.)
- [ ] T107 [US5] Implement combined search + category filter logic

### UI Enhancements

- [ ] T108 [P] [US5] Add "Clear Filters" button
- [ ] T109 [P] [US5] Display "No extensions found" message when search returns empty results
- [ ] T110 [P] [US5] Add extension count badge (e.g., "Showing 15 of 120 extensions")

### Testing

- [ ] T111 [US5] Test search with various terms ("image", "sql", "cache"), verify correct filtering
- [ ] T112 [US5] Test category filter, verify only extensions in selected category appear
- [ ] T113 [US5] Test combined search + category filter
- [ ] T114 [US5] Verify filter performance with 120+ extensions (no noticeable lag)

**Parallel Opportunities**: T108-T110 (UI enhancements can be styled independently)

---

## Phase 8: Polish & Cross-Cutting Concerns

**Goal**: Production readiness, security hardening, performance optimization

### Security & Audit

- [ ] T115 Implement audit logging in backend/src/services/AuditLogger.php (log all extension changes to modifications.log per FR-024)
- [ ] T116 Add input validation middleware in backend to whitelist extension names against known list
- [ ] T117 Add rate limiting to API endpoints (max 10 requests/minute per IP)
- [ ] T118 Security audit: Review all shell_exec() calls, ensure escapeshellarg() is used

### Performance

- [ ] T119 [P] Implement APCu caching for extensions.json in ExtensionManager (5-minute TTL)
- [ ] T120 [P] Add opcache configuration to php.ini for backend API performance
- [ ] T121 Implement virtual scrolling for extension list in frontend (render only visible 20 extensions)

### Documentation

- [ ] T122 [P] Create docs/INSTALLATION.md with step-by-step install guide for end users
- [ ] T123 [P] Create docs/TROUBLESHOOTING.md with common issues and solutions
- [ ] T124 [P] Create docs/API.md documenting all REST endpoints (or link to contracts/extension-api.yaml)

### Testing & Validation

- [ ] T125 Write PHPUnit tests for ExtensionManager (test enable/disable, dependency checking)
- [ ] T126 Write PHPUnit tests for ConfigWriter (test backup/rollback logic)
- [ ] T127 Write PHPUnit tests for PhpService (test start/stop/restart)
- [ ] T128 Create integration test script tests/integration/test_spk_lifecycle.sh (install, modify extensions, uninstall)
- [ ] T129 Verify all Success Criteria from spec.md:
  - SC-001: Installation < 3 minutes
  - SC-002: Extension toggle < 30 seconds
  - SC-003: 95% success rate (test 20 operations)
  - SC-005: UI opens < 2 seconds
  - SC-007: Zero config loss after NAS reboot

**Parallel Opportunities**: T119-T120 (caching) | T122-T124 (documentation) | T125-T127 (unit tests)

---

## Dependency Graph

```
Phase 1 (Setup) ──────────────────────┐
                                       ↓
Phase 2 (Foundational) ────────────────┬───────────────────────┐
                                       ↓                       ↓                       ↓
Phase 3 (US1: Installation) ────→ Phase 4 (US2: UI) ────→ Phase 5 (US3: Toggle)
                                       ↓                       ↑
Phase 6 (US4: Web Station) ────────────┘                       |
Phase 7 (US5: Search) ──────────────────────────────────────────┘
                                       ↓
Phase 8 (Polish) ──────────────────────┴───────────────────────┘
```

**Critical Path**: Phase 1 → Phase 2 → Phase 3 → Phase 4 → Phase 5
**Minimum for MVP**: Phase 1 + Phase 2 + Phase 3

---

## Parallel Execution Opportunities

### Within Phases

**Phase 1 Setup**:
- Download toolchain (T003), PHP source (T006), dependencies (T007) simultaneously
- Write build scripts (T009-T012) in parallel

**Phase 2 Foundational**:
- Create all model classes (T023-T025) concurrently (different files)

**Phase 3 US1**:
- Create package assets (T029-T030, T032-T033, T040-T041, T043-T044) in parallel

**Phase 4 US2**:
- Backend services (T054-T055) + Frontend styling (T060, T063-T064) simultaneously

**Phase 8 Polish**:
- Performance optimizations (T119-T120), documentation (T122-T124), tests (T125-T127) all parallelizable

### Across User Stories (if team has multiple developers)

- US2 (UI Management) and US4 (Web Station) can be developed simultaneously after Phase 2
- US5 (Search) only depends on US2 (UI exists)
- US3 (Toggle) requires US2 UI but not US4/US5

---

## Success Criteria Validation Checklist

After completing all phases, verify:

- [ ] **SC-001**: Time full installation from SPK upload to functioning PHP, must be < 3 minutes
- [ ] **SC-002**: Time extension enable/disable + restart, must be < 30 seconds
- [ ] **SC-003**: Perform 20 random extension toggles, must have ≥19 successes (95%)
- [ ] **SC-004**: Create Web Station virtual host with PHP 8.3, phpinfo() must match UI
- [ ] **SC-005**: Measure UI load time via browser DevTools, must be < 2 seconds
- [ ] **SC-006**: User testing: 10 users find specific extension, ≥9 must succeed within 30 seconds
- [ ] **SC-007**: Reboot NAS, verify extensions.json and config.json are unchanged
- [ ] **SC-008**: Compare manual SSH configuration time vs UI time, must be 80% faster
- [ ] **SC-009**: Create Web Station virtual host end-to-end, must complete < 5 minutes
- [ ] **SC-010**: Check modifications.log contains 100% of test actions (grep for extension_enabled/disabled)

---

## Notes

- **Task IDs** are sequential (T001-T129) for easy reference
- **[P] marker** indicates tasks that can run in parallel with others in the same phase
- **[US#] marker** links tasks to user stories from spec.md
- **File paths** are specified where applicable for implementation clarity
- **Estimated effort**: ~6 weeks with 1 full-time developer, ~3 weeks with 2 developers leveraging parallelization

---

## Next Steps

1. Begin Phase 1 (Setup) immediately - no blockers
2. Prioritize MVP path: Phases 1→2→3 for quickest value delivery
3. After MVP validation, proceed with US2→US3 for full P1 functionality
4. US4 (Web Station) and US5 (Search) can be deferred if needed
5. Phase 8 (Polish) continuous throughout, finalize before production release

**Ready to implement!** 🚀
