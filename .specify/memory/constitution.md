# PHP 8.3 Synology NAS Application Constitution

## Core Principles

### I. Security First (NON-NEGOTIABLE)
- Toute entrée utilisateur doit être validée et sanitisée
- Utilisation systématique de requêtes préparées (PDO) pour les bases de données
- Pas de données sensibles en clair dans le code ou les logs
- Gestion stricte des permissions et de l'authentification
- Protection contre OWASP Top 10 : XSS, injection SQL, CSRF, etc.
- Secrets et configurations sensibles en variables d'environnement uniquement

### II. PHP 8.3 Modern Standards
- Utilisation obligatoire du typage strict (`declare(strict_types=1)`)
- Types de propriétés et de retour explicites partout où possible
- Exploitation des fonctionnalités PHP 8.3 : enums, attributes, readonly, etc.
- PSR-12 pour le style de code
- Namespace et autoloading PSR-4
- Composer pour la gestion des dépendances

### III. Performance et Efficacité
- Code optimisé pour environnement NAS (ressources limitées)
- Mise en cache intelligente (APCu, Redis, ou fichier selon disponibilité)
- Lazy loading et chargement différé quand approprié
- Éviter les requêtes N+1 et optimiser les accès base de données
- Monitoring de la mémoire et des performances
- Pas de librairies lourdes sans justification claire

### IV. Testabilité et Qualité
- Architecture modulaire avec injection de dépendances
- Tests unitaires pour la logique métier critique
- Tests d'intégration pour les composants systèmes
- Séparation claire des responsabilités (SRP)
- Code coverage minimum de 70% pour les fonctionnalités critiques
- Tests exécutables avant chaque commit significatif

### V. Simplicité et Maintenabilité
- KISS et YAGNI : pas de sur-ingénierie
- Code auto-documenté avec noms explicites
- Documentation PHPDoc pour les APIs publiques
- Pas d'abstraction prématurée : 3 occurrences avant factorisation
- Gestion d'erreurs explicite avec messages clairs
- Logs structurés pour le debugging

## Contraintes Environnement Synology

### Configuration Système
- Compatible PHP 8.3 sur DSM 7.x
- Utilisation des chemins Synology standards (`/volume1/`, etc.)
- Respect des limites mémoire NAS (configurable via `php.ini`)
- Support mode CLI et Web selon besoins
- Compatibilité avec les permissions Synology

### Dépendances et Déploiement
- Dépendances minimales et justifiées
- Installation via Composer possible sur le NAS
- Pas de compilation native requise (pure PHP)
- Scripts de déploiement automatisés
- Rollback possible en cas de problème

## Workflow de Développement

### Cycle de Développement
1. Spécification claire de la fonctionnalité
2. Design et architecture si nécessaire
3. Implémentation avec tests
4. Revue de code (auto-revue si seul développeur)
5. Tests en environnement de développement
6. Déploiement sur NAS

### Standards de Code
- Git pour versioning avec messages de commit explicites
- Branches feature pour nouvelles fonctionnalités
- Code review avant merge (même auto-review documentée)
- Pas de code commenté en production (utiliser Git)
- Refactoring continu pour maintenir la qualité

### Gestion des Erreurs
- Exceptions typées pour les erreurs métier
- Logs d'erreurs détaillés en développement
- Messages d'erreur utilisateur clairs en production
- Monitoring et alertes pour erreurs critiques
- Stack traces complètes en mode debug uniquement

## Gouvernance

Cette constitution définit les standards non-négociables du projet. Toute exception doit être documentée et justifiée. Les principes de sécurité (Section I) sont absolus et ne peuvent être contournés.

Le développement doit privilégier la simplicité et la fiabilité sur la sophistication. Une solution simple qui fonctionne est préférable à une architecture complexe "future-proof".

**Version**: 1.0.0 | **Ratified**: 2025-11-24 | **Last Amended**: 2025-11-24
