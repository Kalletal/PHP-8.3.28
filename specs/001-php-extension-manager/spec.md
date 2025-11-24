# Feature Specification: PHP 8.3.28 Extension Manager for Synology NAS

**Feature Branch**: `001-php-extension-manager`
**Created**: 2025-11-24
**Status**: Draft
**Input**: User description: "Au début de l'installation, l'utilisateur doit pouvoir choisir entre toutes les extensions possible de PHP 8.3.28. Une fois l'installation achevée, à la manière de l'application "Web Station", un bouton "Ouvrir" dans le centre de paquet, doit pouvoir ouvrir une fenetre "pop-up" pour afficher à l'écran les extensions actuellement activées. L'utilisateur, via cette fenêtre doit pouvoir activer ou désactiver les extenions qu'il désire et redémarrer le service pour activer ou désactiver les extensions. L'application PHP 8.3.28 doit également être totalement intégré à l'application "Web Station"."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Installation avec sélection d'extensions (Priority: P1)

Un administrateur Synology installe PHP 8.3.28 pour la première fois sur son NAS. Durant le processus d'installation, il voit une liste complète des extensions PHP disponibles (comme mysqli, pdo_mysql, gd, curl, zip, etc.) avec une brève description de chacune. Il peut cocher les extensions dont il a besoin pour ses applications web et décocher celles qu'il n'utilisera pas. Une fois validé, le paquet s'installe avec uniquement les extensions sélectionnées activées.

**Why this priority**: C'est la fonctionnalité de base qui permet de configurer PHP dès l'installation. Sans cette capacité, l'utilisateur devrait activer manuellement les extensions après coup, ce qui complique l'expérience utilisateur.

**Independent Test**: Peut être testé en installant le paquet depuis le Centre de paquets, en sélectionnant différentes combinaisons d'extensions, et en vérifiant via phpinfo() que seules les extensions sélectionnées sont actives après l'installation.

**Acceptance Scenarios**:

1. **Given** l'utilisateur lance l'installation du paquet PHP 8.3.28 depuis le Centre de paquets, **When** il arrive à l'étape de configuration des extensions, **Then** il voit une liste complète de toutes les extensions disponibles pour PHP 8.3.28 avec cases à cocher
2. **Given** l'utilisateur est sur l'écran de sélection des extensions, **When** il coche 5 extensions spécifiques et clique sur Installer, **Then** l'installation se termine avec succès et seules les 5 extensions choisies sont activées
3. **Given** l'utilisateur ne sélectionne aucune extension optionnelle, **When** il procède à l'installation, **Then** seules les extensions PHP core obligatoires sont activées
4. **Given** l'utilisateur sélectionne toutes les extensions disponibles, **When** il installe le paquet, **Then** toutes les extensions sont activées sans erreur de conflit

---

### User Story 2 - Gestion post-installation via bouton "Ouvrir" (Priority: P1)

Après l'installation, l'administrateur ouvre le Centre de paquets, localise le paquet PHP 8.3.28 installé, et clique sur le bouton "Ouvrir" à côté du paquet. Une fenêtre contextuelle (pop-up) s'affiche immédiatement, montrant la liste des extensions actuellement activées et désactivées. L'interface ressemble à celle de Web Station (cohérence visuelle). Il peut facilement voir l'état de chaque extension.

**Why this priority**: C'est le point d'entrée principal pour gérer les extensions après l'installation. Sans ce bouton "Ouvrir", l'utilisateur n'aurait pas d'accès facile à la gestion des extensions.

**Independent Test**: Peut être testé en cliquant sur "Ouvrir" depuis le Centre de paquets après installation, et en vérifiant que la fenêtre pop-up s'affiche correctement avec l'état actuel des extensions.

**Acceptance Scenarios**:

1. **Given** PHP 8.3.28 est installé sur le NAS, **When** l'utilisateur clique sur le bouton "Ouvrir" dans le Centre de paquets, **Then** une fenêtre pop-up s'ouvre et affiche l'interface de gestion des extensions
2. **Given** la fenêtre de gestion est ouverte, **When** l'utilisateur consulte la liste, **Then** il voit toutes les extensions avec leur état actuel (activée/désactivée) clairement indiqué
3. **Given** certaines extensions sont activées et d'autres non, **When** l'utilisateur ouvre la fenêtre, **Then** l'état affiché correspond exactement à la configuration réelle de PHP (vérifiable via phpinfo())
4. **Given** l'utilisateur ferme la fenêtre pop-up, **When** il la rouvre immédiatement, **Then** l'état des extensions affiché est cohérent et n'a pas changé

---

### User Story 3 - Activation/Désactivation dynamique des extensions (Priority: P1)

Dans la fenêtre de gestion des extensions, l'administrateur voit qu'il a besoin d'activer l'extension "imagick" pour un nouveau projet. Il coche simplement la case correspondante, puis clique sur un bouton "Appliquer" ou "Redémarrer le service". Le système désactive brièvement PHP (quelques secondes), applique la modification, et redémarre le service automatiquement. Un message confirme que l'extension est maintenant active. L'utilisateur peut immédiatement utiliser imagick dans ses scripts.

**Why this priority**: C'est la fonctionnalité principale qui apporte la valeur métier. Pouvoir activer/désactiver des extensions sans éditer manuellement php.ini est le cœur de cette application.

**Independent Test**: Peut être testé en désactivant une extension active (vérifier qu'elle disparaît de phpinfo()), puis en la réactivant (vérifier qu'elle réapparaît), le tout sans accès SSH ou édition manuelle de fichiers.

**Acceptance Scenarios**:

1. **Given** l'extension "gd" est désactivée, **When** l'utilisateur coche la case "gd" et clique sur "Appliquer", **Then** le service PHP redémarre et l'extension "gd" devient active
2. **Given** l'extension "mysqli" est active, **When** l'utilisateur décoche la case "mysqli" et applique, **Then** le service redémarre et "mysqli" n'est plus disponible dans phpinfo()
3. **Given** l'utilisateur modifie l'état de 3 extensions simultanément, **When** il applique les changements, **Then** le redémarrage du service applique toutes les modifications en une seule fois
4. **Given** l'utilisateur active une extension, **When** le redémarrage échoue pour une raison quelconque, **Then** un message d'erreur clair s'affiche et l'état précédent est restauré (rollback)
5. **Given** l'utilisateur clique sur "Appliquer", **When** le service redémarre, **Then** l'utilisateur voit un indicateur de progression (spinner ou barre) pendant le redémarrage
6. **Given** le service a redémarré avec succès, **When** les changements sont appliqués, **Then** un message de confirmation s'affiche indiquant que les extensions ont été mises à jour

---

### User Story 4 - Intégration avec Web Station (Priority: P2)

L'administrateur utilise déjà Web Station pour gérer plusieurs sites web sur son NAS. Après avoir installé PHP 8.3.28, il ouvre Web Station et crée un nouveau virtual host. Dans les paramètres du virtual host, il peut sélectionner "PHP 8.3.28" comme version PHP dans un menu déroulant qui liste toutes les versions PHP disponibles (y compris les versions natives DSM et le nouveau PHP 8.3.28 installé). Une fois configuré, ses sites peuvent utiliser PHP 8.3.28 avec les extensions qu'il a activées.

**Why this priority**: L'intégration avec Web Station est essentielle pour l'utilité pratique de l'application. Sans cette intégration, PHP 8.3.28 serait isolé et difficilement utilisable pour des sites web réels.

**Independent Test**: Peut être testé en configurant un virtual host dans Web Station pour utiliser PHP 8.3.28, en créant un script phpinfo() sur ce site, et en vérifiant que la version correcte et les extensions activées sont affichées.

**Acceptance Scenarios**:

1. **Given** PHP 8.3.28 est installé, **When** l'utilisateur ouvre Web Station et crée/édite un virtual host, **Then** PHP 8.3.28 apparaît dans la liste des versions PHP disponibles
2. **Given** un virtual host utilise PHP 8.3.28, **When** l'utilisateur exécute un script PHP sur ce site, **Then** le script s'exécute avec PHP 8.3.28 et les extensions activées sont disponibles
3. **Given** l'utilisateur a plusieurs virtual hosts, **When** il configure certains avec PHP 8.3.28 et d'autres avec PHP 7.4 (DSM natif), **Then** chaque site utilise bien sa version PHP assignée sans interférence
4. **Given** Web Station est ouvert, **When** l'utilisateur consulte les propriétés d'un virtual host utilisant PHP 8.3.28, **Then** les informations de version et d'extensions sont clairement affichées

---

### User Story 5 - Recherche et filtrage des extensions (Priority: P3)

L'administrateur gère un serveur avec de nombreux projets et ne se souvient plus du nom exact de l'extension pour les images. Dans l'interface de gestion des extensions, il utilise un champ de recherche en haut de la liste et tape "image". La liste se filtre instantanément pour afficher uniquement les extensions liées aux images (gd, imagick, exif, etc.). Il peut aussi filtrer par catégorie (Base de données, Graphique, Compression, etc.) pour trouver rapidement ce qu'il cherche.

**Why this priority**: Améliore l'expérience utilisateur pour les listes longues d'extensions (PHP 8.3 a 80+ extensions possibles), mais n'est pas bloquant pour la fonctionnalité de base. Peut être ajouté ultérieurement.

**Independent Test**: Peut être testé en tapant différents termes dans le champ de recherche et en vérifiant que seules les extensions correspondantes sont affichées, sans rechargement de page.

**Acceptance Scenarios**:

1. **Given** la liste complète des extensions est affichée (80+ extensions), **When** l'utilisateur tape "sql" dans le champ de recherche, **Then** seules les extensions contenant "sql" dans leur nom ou description sont affichées
2. **Given** l'utilisateur a filtré la liste par catégorie "Base de données", **When** il consulte les résultats, **Then** seules les extensions liées aux bases de données (mysqli, pdo_mysql, pdo_pgsql, etc.) sont visibles
3. **Given** l'utilisateur a appliqué un filtre de recherche, **When** il efface le champ de recherche, **Then** la liste complète réapparaît immédiatement
4. **Given** aucune extension ne correspond au terme recherché, **When** l'utilisateur tape "xyz123", **Then** un message "Aucune extension trouvée" s'affiche

---

### Edge Cases

- Que se passe-t-il si l'utilisateur essaie d'activer une extension qui nécessite d'autres dépendances système non installées sur le NAS ?
- Comment le système gère-t-il la situation où deux extensions sont incompatibles entre elles ?
- Que se passe-t-il si l'utilisateur active trop d'extensions et dépasse la limite de mémoire disponible sur le NAS ?
- Comment le système réagit-il si le service PHP ne peut pas redémarrer après une modification d'extensions ?
- Que se passe-t-il si l'utilisateur modifie manuellement php.ini via SSH pendant que l'interface graphique est ouverte ?
- Comment gérer les permissions si un utilisateur non-administrateur essaie d'accéder à la gestion des extensions ?
- Que se passe-t-il si Web Station n'est pas installé sur le NAS ? L'intégration doit-elle être optionnelle ?
- Comment le système gère-t-il les mises à jour de PHP 8.3.28 (de 8.3.28 vers 8.3.29) avec préservation des extensions activées ?

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Le système DOIT présenter une liste complète de toutes les extensions disponibles pour PHP 8.3.28 durant le processus d'installation du paquet
- **FR-002**: Le système DOIT permettre à l'utilisateur de sélectionner/désélectionner des extensions individuelles via des cases à cocher durant l'installation
- **FR-003**: Le système DOIT afficher une description courte de chaque extension pour aider l'utilisateur à comprendre son utilité
- **FR-004**: Le système DOIT installer et activer uniquement les extensions sélectionnées par l'utilisateur lors de l'installation initiale
- **FR-005**: Le système DOIT fournir un bouton "Ouvrir" dans le Centre de paquets Synology qui lance l'interface de gestion des extensions
- **FR-006**: Le système DOIT ouvrir une fenêtre pop-up (style Web Station) lorsque l'utilisateur clique sur "Ouvrir" depuis le Centre de paquets
- **FR-007**: La fenêtre de gestion DOIT afficher la liste complète des extensions avec leur état actuel (activée/désactivée)
- **FR-008**: Le système DOIT permettre à l'utilisateur d'activer ou de désactiver n'importe quelle extension via l'interface graphique
- **FR-009**: Le système DOIT fournir un bouton "Appliquer" ou "Redémarrer le service" pour appliquer les modifications d'extensions
- **FR-010**: Le système DOIT redémarrer automatiquement le service PHP 8.3.28 après application des modifications d'extensions
- **FR-011**: Le système DOIT afficher un indicateur de progression (spinner ou barre) pendant le redémarrage du service
- **FR-012**: Le système DOIT afficher un message de confirmation une fois les modifications appliquées avec succès
- **FR-013**: Le système DOIT afficher un message d'erreur clair si le redémarrage du service échoue
- **FR-014**: Le système DOIT restaurer l'état précédent des extensions (rollback) si l'application des modifications échoue
- **FR-015**: Le système DOIT s'enregistrer auprès de Web Station pour apparaître comme version PHP disponible
- **FR-016**: Les utilisateurs de Web Station DOIVENT pouvoir sélectionner "PHP 8.3.28" dans la liste des versions PHP lors de la configuration d'un virtual host
- **FR-017**: Les sites web configurés pour utiliser PHP 8.3.28 DOIVENT exécuter leurs scripts avec cette version et avoir accès aux extensions activées
- **FR-018**: Le système DOIT persister la configuration des extensions entre les redémarrages du NAS
- **FR-019**: Le système DOIT vérifier que l'utilisateur possède les privilèges administrateur avant d'autoriser les modifications d'extensions
- **FR-020**: Le système DOIT afficher le statut du service PHP (en cours d'exécution/arrêté) dans l'interface de gestion
- **FR-021**: Le système DOIT permettre de modifier plusieurs extensions simultanément avant d'appliquer les changements (batch mode)
- **FR-022**: Le système DOIT masquer les extensions dont les dépendances système ne sont pas installées sur le NAS, afin de présenter uniquement les extensions réellement utilisables
- **FR-023**: L'interface DOIT être disponible en Anglais, Français, Allemand et Chinois (sous-ensemble couvrant 80% des utilisateurs Synology)
- **FR-024**: Le système DOIT logger toutes les modifications d'extensions dans les journaux système Synology pour traçabilité

### Key Entities

- **PHP Extension**: Représente un module PHP activable/désactivable. Attributs clés : nom unique (ex: "mysqli"), nom d'affichage (ex: "MySQL Improved"), description fonctionnelle, état actuel (activée/désactivée), catégorie (Base de données, Graphique, Compression, etc.), dépendances système éventuelles
- **Configuration PHP**: Représente l'état global de la configuration PHP 8.3.28. Attributs clés : liste des extensions activées, version PHP, chemin vers php.ini, statut du service (running/stopped), date de dernière modification
- **Virtual Host (Web Station)**: Représente un site web configuré dans Web Station. Relation : peut être associé à une version PHP spécifique, dont PHP 8.3.28
- **Modification Log**: Représente une trace d'audit des changements. Attributs : horodatage, utilisateur ayant effectué la modification, liste des extensions modifiées (avant/après), succès ou échec de l'opération

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Les utilisateurs peuvent installer PHP 8.3.28 et sélectionner leurs extensions en moins de 3 minutes sans recourir à SSH ou édition manuelle de fichiers
- **SC-002**: Les utilisateurs peuvent activer ou désactiver une extension et voir le changement appliqué en moins de 30 secondes (incluant le redémarrage du service)
- **SC-003**: 95% des modifications d'extensions s'appliquent avec succès du premier coup sans erreur de redémarrage
- **SC-004**: Les sites web configurés via Web Station avec PHP 8.3.28 fonctionnent correctement avec les extensions activées, vérifiable via phpinfo()
- **SC-005**: L'interface de gestion s'ouvre en moins de 2 secondes après avoir cliqué sur "Ouvrir" dans le Centre de paquets
- **SC-006**: 90% des utilisateurs trouvent l'extension qu'ils recherchent en moins de 30 secondes (via navigation ou recherche si implémentée)
- **SC-007**: Zéro perte de configuration d'extensions après un redémarrage ou une mise à jour du NAS
- **SC-008**: Réduction de 80% du temps nécessaire pour configurer PHP par rapport à une configuration manuelle via SSH et édition de php.ini
- **SC-009**: L'intégration avec Web Station permet de créer un virtual host fonctionnel utilisant PHP 8.3.28 en moins de 5 minutes
- **SC-010**: Les logs système contiennent 100% des modifications d'extensions pour permettre l'audit et le dépannage

## Assumptions

1. Le NAS Synology dispose des ressources système suffisantes pour exécuter PHP 8.3.28 (au minimum DSM 7.x)
2. Les extensions PHP 8.3.28 peuvent être pré-compilées et empaquetées avec l'application, ou téléchargées dynamiquement
3. L'utilisateur qui installe le paquet possède les privilèges administrateur sur le NAS
4. Web Station est déjà installé sur le NAS pour que l'intégration fonctionne (ou l'intégration est optionnelle si Web Station est absent)
5. Le service PHP peut être redémarré sans affecter les sessions utilisateur en cours sur d'autres versions PHP
6. Les extensions incompatibles entre elles sont rares et documentées (gestion des conflits peut être ajoutée en P3)
7. La limite de mémoire PHP par défaut est suffisante pour les extensions couramment utilisées
8. Les chemins standards Synology (/volume1/...) sont utilisés pour stocker la configuration PHP
9. L'interface utilisateur respecte les guidelines de design de Synology DSM pour cohérence visuelle
10. Les traductions de l'interface couvrent les langues principales (Anglais, Français, Allemand, Chinois) comme défini dans FR-023, extensibles ultérieurement

## Dependencies

- **Synology DSM 7.x ou supérieur**: Requis pour l'API du Centre de paquets et l'intégration système
- **Web Station**: Nécessaire pour l'intégration des virtual hosts (User Story 4)
- **Compilations PHP 8.3.28**: Les binaires PHP 8.3.28 et toutes les extensions doivent être disponibles pour l'architecture du NAS
- **Privilèges système**: L'application doit avoir les droits pour modifier php.ini et redémarrer les services
- **API Synology Package Center**: Pour enregistrer le bouton "Ouvrir" et ouvrir l'interface en pop-up

## Out of Scope

Les éléments suivants sont explicitement exclus de cette spécification :

- Configuration avancée de php.ini (limites mémoire, timeouts, etc.) - seules les extensions sont gérées
- Installation d'extensions personnalisées (PECL) depuis Internet - seules les extensions pré-packagées sont disponibles
- Support de versions PHP autres que 8.3.28
- Gestion multi-utilisateurs avec permissions granulaires (seul l'administrateur peut modifier les extensions)
- Interface en ligne de commande (CLI) pour gérer les extensions
- Notifications push ou email lors de modifications d'extensions
- Rollback vers une configuration antérieure (seulement rollback immédiat en cas d'échec)
- Statistiques d'utilisation des extensions
- Comparaison de configurations PHP entre différents environnements
