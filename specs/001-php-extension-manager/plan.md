# Implementation Plan: PHP 8.3.28 Extension Manager for Synology NAS

**Branch**: `001-php-extension-manager` | **Date**: 2025-11-24 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/001-php-extension-manager/spec.md`

## Summary

Développer un gestionnaire d'extensions PHP 8.3.28 pour Synology DS920+ (Geminilake, DSM 7.2.2) permettant aux utilisateurs de sélectionner, activer et désactiver des extensions PHP via une interface graphique intégrée au Centre de paquets, avec intégration complète à Web Station. L'application nécessite la cross-compilation de PHP 8.3.28 et de 100+ extensions en mode shared, en utilisant la toolchain officielle Synology pour l'architecture Geminilake.

## Technical Context

**Language/Version**: PHP 8.3.28 (à compiler), HTML5/JavaScript/CSS3 pour l'interface web, Shell scripts pour l'empaquetage SPK

**Primary Dependencies**:
- Synology DSM 7.2.2 API (Package Center, Web Station integration)
- Synology Geminilake Toolchain (pour cross-compilation PHP)
- PHP 8.3.28 source code
- 100+ PHP extensions sources (à déterminer exactement en Phase 0)
- jQuery/Bootstrap ou équivalent pour l'interface web (selon standards Synology)

**Build Environment**:
- VM Linux de compilation : gilles@10.64.0.251 (accès SSH)
- Synology Toolchain pour architecture Geminilake (DSM 7.2)
- Cross-compilation requise (build sur Linux x64 → target Geminilake)

**Storage**:
- Configuration : fichiers INI dans `/var/packages/PHP8328/target/etc/` (ou chemin Synology standard)
- Logs : `/var/packages/PHP8328/var/logs/`
- Binaires : `/var/packages/PHP8328/target/bin/` et `/var/packages/PHP8328/target/lib/php/extensions/`
- État des extensions : fichier JSON ou SQLite léger pour tracking

**Testing**:
- Tests unitaires : PHPUnit pour la logique backend PHP
- Tests d'intégration : Scripts shell pour tester installation/désinstallation SPK
- Tests fonctionnels : Tests manuels sur DS920+ réel avec vérification phpinfo()
- Tests Web Station : Validation virtual hosts avec PHP 8.3.28

**Target Platform**:
- Synology DS920+ (Geminilake architecture)
- DSM 7.2.2 minimum
- Compatible avec Package Center et Web Station
- Mode CLI et PHP-FPM supportés

**Project Type**: Web application + System package
- Backend: Scripts PHP pour gestion configuration + API REST/JSON
- Frontend: Interface web pop-up (HTML/JS/CSS)
- System: SPK package avec scripts d'installation/mise à jour

**Performance Goals**:
- Ouverture interface < 2 secondes (SC-005)
- Redémarrage service PHP < 30 secondes (SC-002)
- Installation complète < 3 minutes (SC-001)
- Support 100+ extensions sans dégradation performance interface

**Constraints**:
- Empreinte mémoire minimale sur NAS (ressources limitées DS920+)
- Compatibilité stricte avec permissions Synology
- Pas de modification des packages système DSM
- Rollback obligatoire en cas d'échec modification
- Toutes extensions compilées en shared (pas de static linking)

**Scale/Scope**:
- 100+ extensions PHP à compiler et gérer
- 4 langues supportées (EN, FR, DE, ZH)
- Support multi-virtual-hosts via Web Station
- Usage monoposte (1 administrateur à la fois)

**Critical Technical Challenges** (à résoudre en Phase 0):
- NEEDS CLARIFICATION: Liste exacte des 100+ extensions PHP 8.3.28 à compiler
- NEEDS CLARIFICATION: Dépendances système requises pour chaque extension (librairies Geminilake)
- NEEDS CLARIFICATION: API Synology Package Center pour enregistrer bouton "Ouvrir"
- NEEDS CLARIFICATION: API Web Station pour enregistrement version PHP
- NEEDS CLARIFICATION: Format exact du package SPK et structure WIZARD_UIFILES pour sélection extensions
- NEEDS CLARIFICATION: Méthode détection dépendances système manquantes au runtime
- NEEDS CLARIFICATION: Outil de build automatisé pour cross-compilation (Makefile, CMake, ou script custom)

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

### Security First (NON-NEGOTIABLE)
- ✅ **PASS**: Interface web nécessite authentification DSM admin (FR-019)
- ✅ **PASS**: Modification php.ini via API sécurisée, pas d'injection de code
- ✅ **PASS**: Validation des noms d'extensions contre whitelist (évite path traversal)
- ✅ **PASS**: Logs système pour audit (FR-024)
- ⚠️ **ATTENTION**: Vérifier CSRF protection pour actions de modification d'extensions
- ⚠️ **ATTENTION**: Variables d'environnement pour secrets (si clés API Synology)

### PHP 8.3 Modern Standards
- ✅ **PASS**: Code backend PHP avec `declare(strict_types=1)`
- ✅ **PASS**: Typage strict pour toutes fonctions et propriétés
- ✅ **PASS**: PSR-12 style, PSR-4 autoloading
- ✅ **PASS**: Enums pour états d'extensions, readonly properties pour config immutable
- ⚠️ **ATTENTION**: Composer pour dépendances backend (vérifier compatibilité avec SPK)

### Performance et Efficacité
- ✅ **PASS**: Extensions compiled shared (économie mémoire vs static)
- ✅ **PASS**: Mise en cache liste extensions (éviter parsing répété)
- ✅ **PASS**: Lazy loading interface (charge uniquement extensions visibles)
- ✅ **PASS**: Pas de framework lourd (interface simple HTML/JS natif ou léger)
- ⚠️ **ATTENTION**: Monitoring mémoire pendant activation multiple extensions

### Testabilité et Qualité
- ✅ **PASS**: Architecture modulaire (séparation config, service, API, UI)
- ✅ **PASS**: Injection de dépendances pour services
- ✅ **PASS**: Tests PHPUnit pour logique métier critique (activation/désactivation)
- ⚠️ **ATTENTION**: Code coverage 70% minimum pour services critiques
- ⚠️ **ATTENTION**: Tests d'intégration pour rollback en cas d'échec

### Simplicité et Maintenabilité
- ✅ **PASS**: KISS: pas de framework complexe, code simple et direct
- ✅ **PASS**: YAGNI: seulement fonctionnalités spec (pas de features bonus)
- ✅ **PASS**: PHPDoc pour APIs publiques
- ✅ **PASS**: Pas d'abstraction prématurée (factorisation après 3 occurrences)

### Contraintes Environnement Synology
- ✅ **PASS**: Compatible DSM 7.2.2 sur Geminilake
- ✅ **PASS**: Chemins standards Synology (`/var/packages/`, `/volume1/`)
- ✅ **PASS**: Respect limites mémoire NAS
- ✅ **PASS**: Support CLI (php) et FPM (php-fpm)
- ✅ **PASS**: Permissions Synology respectées

### Dépendances et Déploiement
- ⚠️ **EXCEPTION JUSTIFIÉE**: Compilation native requise (PHP 8.3.28 + extensions)
  - **Justification**: DSM 7.2.2 ne fournit pas PHP 8.3.28, compilation obligatoire
  - **Mitigation**: Cross-compilation sur VM Linux dédiée, binaires pré-compilés dans SPK
- ✅ **PASS**: Dépendances minimales (seulement librairies système Geminilake)
- ✅ **PASS**: Scripts de déploiement automatisés (SPK avec scripts d'install)
- ✅ **PASS**: Rollback possible (backup config avant modification)

**GATE STATUS**: ✅ **PASSED WITH JUSTIFIED EXCEPTION**

## Project Structure

### Documentation (this feature)

```text
specs/001-php-extension-manager/
├── plan.md              # This file (/speckit.plan command output)
├── research.md          # Phase 0 output (toolchain, APIs, SPK format)
├── data-model.md        # Phase 1 output (entities: Extension, Config, Log)
├── quickstart.md        # Phase 1 output (dev setup, build, test)
├── contracts/           # Phase 1 output (API REST pour interface)
│   └── extension-api.yaml   # OpenAPI spec pour backend
└── tasks.md             # Phase 2 output (/speckit.tasks command - NOT created yet)
```

### Source Code (repository root)

```text
# Option 2: Web application (backend PHP + frontend web interface)

backend/
├── src/
│   ├── models/
│   │   ├── Extension.php           # Entité Extension (nom, état, catégorie, dépendances)
│   │   ├── PhpConfig.php            # Configuration PHP globale
│   │   └── ModificationLog.php      # Log des modifications
│   ├── services/
│   │   ├── ExtensionManager.php     # Service principal: activation/désactivation
│   │   ├── PhpService.php           # Gestion service PHP (start/stop/restart)
│   │   ├── ConfigWriter.php         # Écriture php.ini et extensions .ini
│   │   └── DependencyChecker.php    # Vérification dépendances système
│   ├── api/
│   │   ├── ExtensionController.php  # API REST endpoints
│   │   └── ServiceController.php    # Status service, restart, logs
│   └── lib/
│       └── WebStationIntegration.php # Intégration avec Web Station
├── tests/
│   ├── unit/
│   │   ├── ExtensionManagerTest.php
│   │   └── ConfigWriterTest.php
│   └── integration/
│       └── PhpServiceTest.php
├── composer.json                     # Dépendances (PHPUnit, PSR packages)
└── public/
    └── index.php                     # Entry point API REST

frontend/
├── src/
│   ├── index.html                    # Interface principale (pop-up DSM)
│   ├── css/
│   │   └── styles.css                # Styles conformes DSM UI
│   ├── js/
│   │   ├── app.js                    # Logique interface
│   │   ├── api-client.js             # Appels API REST backend
│   │   └── i18n.js                   # Internationalisation (EN/FR/DE/ZH)
│   └── locales/
│       ├── en.json
│       ├── fr.json
│       ├── de.json
│       └── zh.json
└── tests/
    └── e2e/                          # Tests fonctionnels (optionnel)

package/
├── INFO                              # Métadonnées SPK package
├── PACKAGE_ICON.PNG                  # Icône package
├── WIZARD_UIFILES/                   # Interface wizard installation
│   ├── install_uifile.sh             # Script UI sélection extensions
│   └── upgrade_uifile.sh             # Script UI upgrade
├── scripts/
│   ├── start-stop-status             # Script contrôle service PHP
│   ├── installer                     # Script installation SPK
│   ├── preinst                       # Pre-installation
│   ├── postinst                      # Post-installation
│   ├── preuninst                     # Pre-uninstall
│   ├── postuninst                    # Post-uninstall
│   └── preupgrade                    # Pre-upgrade
├── conf/
│   ├── privilege                     # Définition permissions
│   └── resource                      # Ressources requises
└── target/                           # Contenu installé sur NAS
    ├── bin/
    │   ├── php                       # PHP 8.3.28 CLI
    │   └── php-fpm                   # PHP-FPM 8.3.28
    ├── lib/
    │   └── php/
    │       └── extensions/           # 100+ .so extensions compilées
    ├── etc/
    │   ├── php.ini                   # Configuration PHP
    │   └── php-fpm.conf              # Configuration FPM
    └── ui/                           # Frontend web (copié depuis frontend/src/)

build/
├── toolchain/                        # Synology toolchain Geminilake (à télécharger)
├── php-8.3.28/                       # Sources PHP (à télécharger)
├── extensions/                       # Sources extensions individuelles
├── Makefile                          # Build automation
├── configure.sh                      # Script configuration PHP pour Synology
└── build-all.sh                      # Script compilation complète

docs/
├── DEVELOPMENT.md                    # Guide développement local
├── BUILDING.md                       # Guide cross-compilation PHP
└── DEPLOYMENT.md                     # Guide déploiement SPK sur NAS
```

**Structure Decision**: Architecture web application avec backend PHP RESTful et frontend JavaScript léger. Le backend gère la logique métier (modification php.ini, restart service) tandis que le frontend fournit l'interface utilisateur pop-up intégrée à DSM. La structure `package/` contient tous les éléments nécessaires à la création du SPK Synology. Le répertoire `build/` est dédié à la cross-compilation de PHP 8.3.28 et ses extensions sur la VM Linux distante.

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| Compilation native requise (Constitution: "Pas de compilation native requise") | DSM 7.2.2 ne fournit pas PHP 8.3.28. Il faut compiler PHP from source avec 100+ extensions pour Geminilake. | Utiliser PHP natif DSM: Version obsolète (7.4 ou 8.0), pas 8.3.28. Télécharger binaires tiers: Risque sécurité, pas de garantie compatibilité Geminilake. |

## Phase 0: Outline & Research

**Status**: TO DO

**Research Tasks** (génération `research.md` à venir):

1. **Synology Toolchain Geminilake**
   - Télécharger et configurer toolchain officielle Synology pour DSM 7.2 Geminilake
   - Documenter variables d'environnement et chemins de cross-compilation
   - Valider compilateur GCC version et flags de compilation

2. **Liste complète des 100+ extensions PHP 8.3.28**
   - Extensions obligatoires: cli, openssl, gd, mysql, PDO, mbstring, tokenizer, bcmath, xml, dom, curl, zip, fpm
   - Extensions complémentaires: pdo_mysql, pdo_pgsql, mysqli, pgsql, sqlite3, json, session, filter, hash, ctype, iconv, simplexml, xmlreader, xmlwriter, fileinfo, posix, sockets, exif, gettext, intl, soap, opcache, etc.
   - Total exact à déterminer (viser 100-120 extensions standard PHP)

3. **Dépendances système pour chaque extension**
   - Cartographier librairies système Geminilake requises (libssl, libcurl, libpng, libjpeg, libzip, libxml2, etc.)
   - Identifier extensions nécessitant dépendances externes vs core PHP
   - Méthode de détection runtime (ldd, file probing)

4. **Synology Package Center API**
   - Documentation API pour enregistrer bouton "Ouvrir" personnalisé
   - Format fichier INFO (métadonnées package)
   - Structure WIZARD_UIFILES pour interface sélection extensions à l'installation
   - Hooks lifecycle: preinst, postinst, start-stop-status, etc.

5. **Web Station Integration API**
   - API ou fichier config pour enregistrer nouvelle version PHP
   - Format backend profile pour Web Station
   - Chemin socket PHP-FPM ou configuration FastCGI
   - Validation compatibilité multi-versions PHP

6. **SPK Package Format**
   - Structure tar.gz SPK (INFO, scripts/, conf/, target/)
   - Signature et packaging avec Synology toolkit
   - Best practices permissions et privilèges
   - Méthode upgrade préservant configuration extensions

7. **Build Automation**
   - Évaluer Makefile vs script shell custom pour orchestration build
   - Flags de compilation PHP optimisés pour Geminilake (--enable-shared, --with-config-file-path, etc.)
   - Compilation parallèle extensions (make -j)
   - Stripping binaires pour réduire taille SPK

8. **Best Practices PHP Service Management**
   - Gestion sécurisée restart service PHP sans interruption autres versions
   - Stratégie rollback atomique (backup/restore php.ini)
   - Logging structured pour debugging
   - Health check service après restart

## Phase 1: Design & Contracts

**Status**: TO DO (after Phase 0 research complete)

**Artifacts to generate**:
- `data-model.md`: Modèles Extension, PhpConfig, ModificationLog
- `contracts/extension-api.yaml`: OpenAPI spec endpoints REST
- `quickstart.md`: Guide setup développement et build

**Outputs**:
- Entity definitions with validation rules
- API contracts (REST endpoints)
- Developer quickstart guide
- Updated agent context

## Next Steps

1. Execute Phase 0 research tasks → generate `research.md`
2. Resolve all NEEDS CLARIFICATION items
3. Execute Phase 1 design → generate artifacts
4. Proceed to Phase 2 task breakdown via `/speckit.tasks`

---

**Ready for**: Phase 0 research execution
