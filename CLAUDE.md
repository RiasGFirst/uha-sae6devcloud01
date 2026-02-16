# GEMINI.md - Contexte du Projet SAE 6 DevCloud

*Ce fichier est maintenu par Gemini, votre mentor socratique, pour suivre l'avancement du projet et les concepts que vous maîtrisez.*

## Description du Projet

Projet d'infrastructure universitaire (SAE 6) combinant :
- Une **API microservice** Python (Address Book Service)
- Une **infrastructure complète** de déploiement en production sur Kubernetes

**Objectif pédagogique** : Mettre en place une infrastructure complète avec GitLab et un cluster Kubernetes prêt pour la production.

---

## Architecture Globale

| Composant | Technologie | Rôle |
|-----------|------------|------|
| Hyperviseur | ProxMox | Virtualisation des 4 VMs |
| Provisionneur | Terraform | Création et configuration des VMs |
| Configurateur | Ansible | Configuration des serveurs |
| Orchestrateur | Kubernetes (K3S) | Déploiement des applications |
| Registre | GitLab Registry | Stockage des images Docker |
| API | Python Tornado | Service d'adresses |

### VMs déployées :
- `uha-gitlab` : GitLab + DNS + Registry
- `uha-k3s-master` : Noeud maître Kubernetes
- `uha-k3s-worker1` : Noeud worker Kubernetes
- `uha-k3s-worker2` : Noeud worker Kubernetes

---

## Structure du Projet

```
/
├── ansible/          # Configuration Ansible (à compléter)
├── api/              # API Address Book (Python/Tornado)
│   ├── addrservice/  # Code source principal
│   ├── configs/      # Configuration YAML
│   ├── data/         # Données de test
│   ├── schema/       # JSON Schema de validation
│   └── tests/        # Tests unitaires et intégration
├── kubernetes/       # Manifests K8s (à compléter)
├── terraform/        # Infrastructure as Code (à compléter)
└── docs/             # Documentation technique
```

---

## Technologies Utilisées

### Backend (API)
- Python 3 avec Tornado (async/await)
- aiohttp, PyYAML, jsonschema
- Logging canonique (logfmt)

### Quality Assurance
- mypy (type checking)
- flake8 (linting)
- coverage + unittest

### Infrastructure
- Terraform, Ansible, Kubernetes (K3S), Docker, ProxMox

---

## Commandes Utiles

```bash
# API - Démarrage serveur
cd api && python3 addrservice/tornado/server.py --port 8080 --config ./configs/addressbook-local.yaml --debug

# QA
./run.py lint        # flake8
./run.py typecheck   # mypy
./run.py test        # tous les tests
```

---

## Conventions Git

- Branche principale : `main`
- Format des commits : `type: description #issue`
- Types : `feat`, `fix`, `docs`, `refactor`, `test`, `chore`

---

## Etat d'Avancement

### Fait
- [x] Structure des dossiers du projet
- [x] API Address Book complète (code source)
- [x] Documentation API (README_API.md)
- [x] Tests unitaires et d'intégration
- [x] README pour chaque module
- [x] Documentation setup ProxMox
- [x] Dockerfile pour l'API
- [x] Configuration Terraform
- [x] Structure Ansible (ansible.cfg, inventaire)
- [x] Playbooks Ansible
- [x] Création automatique repository GitLab
- [x] Manifests Kubernetes (API Deployment et Service) #27
- [x] Ajout et gestion des variables CI/CD GitLab
- [x] CI/CD GitLab
- [x] Issue #24 terminée : Pipeline CI/CD complet

- [x] Issue #30 terminée : Paramétrage complet et script de déploiement

### A faire
- [ ] Manifests Kubernetes (à affiner)

---

## Concepts Acquis par l'Utilisateur

*(Section mise à jour par le mentor après vérification)*

### ProxMox
- [x] Installation et configuration de base
- [x] Gestion des repositories (entreprise vs no-subscription)
- [x] Création de rôles avec privilèges spécifiques (principe du moindre privilège)
- [x] Création d'utilisateurs et assignation de rôles (ACL)
- [x] Création de templates VM avec cloud-init
- [x] Utilisation de libguestfs-tools pour personnaliser les images cloud
- [x] Configuration qemu-guest-agent

### Terraform
- [x] Expérience préalable (init/plan/apply)
- [x] Provider Proxmox (telmate/proxmox)
- [x] Ressources avec for_each et maps
- [x] Variables avec types complexes (map of objects)
- [x] Gestion des secrets (sensitive, .gitignore sur tfvars)
- [x] templatefile() pour génération dynamique
- [x] local_file pour écrire des fichiers (inventaire Ansible)
- [x] Outputs pour exposer des valeurs
- [x] Lock file (.terraform.lock.hcl) et reproductibilité
- [x] Injection de clés SSH via cloud-init (sshkeys)
- [x] Lecture du plan Terraform (symboles ~, -/+, +, -)
- [x] `output "nom" { value = ... }` pour exposer des valeurs.
- [x] `terraform apply -auto-approve` pour l'exécution non interactive.

### Ansible
- [x] Structure de base (ansible.cfg, inventory.ini, playbooks/, templates/)
- [x] Configuration ansible.cfg (inventory, host_key_checking, interpreter_python)
- [x] Directive private_key_file pour authentification SSH par clé
- [x] Section [privilege_escalation] et become
- [x] Inventaire INI avec groupes et variables [group:vars]
- [x] Commande ansible-config pour explorer les options
- [x] Module ping pour tester la connectivité
- [x] Structure d'un playbook (name, hosts, tasks)
- [x] Module apt (update_cache, upgrade, autoremove, purge, clean)
- [x] Module stat + register pour vérifier l'existence d'un fichier
- [x] Module reboot avec conditions (when)
- [x] Module command pour exécuter des commandes shell
- [x] Option --limit pour cibler un host spécifique
- [x] Commande find avec -atime/-amin pour nettoyage sélectif
- [x] Module shell vs command (shell pour pipes/redirections, command par défaut)
- [x] Module service (state, enabled)
- [x] Paramètre creates pour idempotence avec shell/command
- [x] Concept d'idempotence (changed=0 sur seconde exécution)
- [x] Module template pour déployer des fichiers Jinja2
- [x] Templates Jinja2 (fichiers .j2, syntaxe {{ }} et {% %})
- [x] Variable group_names pour conditionnel selon les groupes
- [x] Directive {% set %} pour définir des variables dans le template
- [x] Filtres Jinja2 : upper, format (syntaxe printf %-Xs)
- [x] Variable ansible_facts pour accéder aux facts (nouvelle syntaxe)
- [x] Handlers avec notify pour redémarrage conditionnel de services
- [x] Multiple plays dans un seul playbook (hosts différents)
- [x] hostvars et groups pour accéder aux variables d'autres hosts
- [x] Module copy avec paramètre content pour créer des fichiers inline
- [x] Centralisation des variables de configuration avec `group_vars/all.yml`
- [x] Utilisation de `vars:` dans un playbook pour définir des variables locales construites
- [x] Centralisation des variables de configuration avec `group_vars/all.yml`
- [x] Utilisation de `vars:` dans un playbook pour définir des variables locales construites

### DNS / BIND9
- [x] Structure BIND9 (named.conf.local, named.conf.options, db.zone)
- [x] Enregistrements DNS : SOA, NS, A, CNAME
- [x] Forwarders DNS pour résolution externe
- [x] Conflit systemd-resolved avec BIND9 (doit être désactivé)
- [x] Commandes named-checkconf et named-checkzone pour validation

### GitLab CE
- [x] Installation via apt avec EXTERNAL_URL en variable d'environnement
- [x] Certificat SSL auto-signé avec openssl et SAN (Subject Alternative Name)
- [x] Configuration gitlab.rb (external_url, letsencrypt, registry)
- [x] Commande gitlab-ctl reconfigure pour appliquer les changements
- [x] Fichier initial_root_password pour le mot de passe root initial
- [x] GitLab Registry sur port 5050

### GitLab Runner
- [x] Installation via script officiel packages.gitlab.com
- [x] Registration avec gitlab-runner register --non-interactive
- [x] Executor docker avec --docker-image et --docker-dns
- [x] Option --tls-ca-file pour certificats auto-signés
- [x] Récupération du token via gitlab-rails runner (méthode legacy)

### Ansible (compléments)
- [x] Module copy avec remote_src: yes pour copier sur la machine distante
- [x] Module lineinfile avec regexp pour remplacer des lignes existantes
- [x] async/poll pour les tâches longues (installation GitLab)
- [x] Handlers et ordre d'exécution (fin du play, problème si échec avant)
- [x] Pattern idempotence : créer un fichier marqueur + stat + when
- [x] Différence entre flush_handlers et restart explicite
- [x] Module gitlab_project_variable et paramètre validate_certs pour la gestion des certificats auto-signés
- [x] Débogage avancé : isoler une erreur en séparant les tâches
- [x] Analyse des contraintes de l'API GitLab (ex: variables masquées sur une seule ligne)
- [x] `delegate_to: localhost` pour exécuter une tâche sur la machine de contrôle

### Docker
- [x] Image de base slim (python:3.8-slim) pour réduire la taille
- [x] Instructions de base : FROM, WORKDIR, EXPOSE, COPY, RUN, CMD
- [x] Utilisateur non-root avec adduser et instruction USER
- [x] Optimisation des layers (ordre COPY requirements.txt → pip install → COPY code)
- [x] Option --no-cache-dir avec pip pour réduire la taille de l'image
- [x] Fichier .dockerignore pour exclure fichiers du build
- [x] Exclusion __pycache__/ et fichiers de test/documentation

### Kubernetes (compléments)
- [x] Différence entre `port`, `targetPort` et `nodePort`
- [x] Rôle du `port` (interne au cluster)
- [x] Rôle du `targetPort` (port du conteneur)
- [x] Rôle du `nodePort` (port externe sur les nœuds)
- [x] Plage de ports autorisée pour les `nodePort` (30000-32767 par défaut)
- [x] Création de templates de manifests Kubernetes avec l'extension `.j2`
- [x] Création de templates de manifests Kubernetes avec l'extension `.j2`

### GitLab Rails Runner
- [x] gitlab-rails runner pour interagir avec GitLab sans API token
- [x] User.find_by(username: 'root') pour trouver un utilisateur
- [x] user.keys.create! pour ajouter une clé SSH
- [x] user.keys.pluck(:title).include? pour vérifier si clé existe
- [x] Project.find_by(name: '...') pour trouver un projet
- [x] project.present? et project.empty_repo? pour vérifications
- [x] Projects::CreateService.new(user, {}).execute pour créer un projet

### Ansible (compléments session #23)
- [x] lookup('file', path) pour lire le contenu d'un fichier local
- [x] Concaténation Jinja2 avec ~ (pas d'imbrication {{ }} dans {{ }})
- [x] environment: pour définir des variables d'environnement par tâche
- [x] GIT_SSH_COMMAND pour personnaliser la commande SSH de git
- [x] -o StrictHostKeyChecking=no pour désactiver vérification host SSH
- [x] playbook_dir pour obtenir le chemin absolu du dossier du playbook
- [x] hostvars[groups['group'][0]]['var'] pour accès cross-play variables

### GitLab CI/CD
- [x] Structure d'un pipeline : `stages`, `jobs`
- [x] Définition d'un job : `stage`, `image` (`name`, `entrypoint`)
- [x] Surcharge de l'entrypoint (`entrypoint: [""]`) et compréhension de son utilité
- [x] Exécution de commandes avec `script` et `before_script`
- [x] Utilisation de linters (Hadolint) pour la qualité du Dockerfile
- [x] Compréhension du mécanisme d'échec de job via les codes de sortie (0 pour succès, non-zéro pour échec)
- [x] Débogage d'un job CI avec `pwd` et `ls` pour vérifier le contexte d'exécution
- [x] Build d'images Docker sans `dind` avec Kaniko (`executor`)
- [x] Configuration de l'authentification au registry GitLab pour Kaniko via `config.json`
- [x] Utilisation des variables CI/CD prédéfinies (`CI_REGISTRY_USER`, `CI_REGISTRY_PASSWORD`, `CI_REGISTRY`, `CI_REGISTRY_IMAGE`, `CI_COMMIT_SHA`)
- [x] Déploiement sur Kubernetes avec `kubectl` depuis un job CI
- [x] Gestion des secrets (Kubeconfig) via les variables CI/CD du projet (encodage Base64)
- [x] Décodage de variables Base64 avec `echo $VAR | base64 --decode`
- [x] Application de manifests K8s avec `kubectl apply -f <dossier>`
- [x] Vérification d'un déploiement avec `kubectl rollout status deployment/<name>`
- [x] Exécution conditionnelle de jobs avec `rules: - if: '$CI_COMMIT_BRANCH == "..."'`

### Shell Scripting (Bash)
- [x] Shebang `#!/bin/bash`
- [x] `set -e` pour arrêter le script en cas d'erreur
- [x] `if [ -f "fichier" ]; then source fichier; fi` pour charger une configuration
- [x] Boucle `while [ -z "$VAR" ]; do ... done` pour forcer la saisie
- [x] `read -p "Prompt: " VAR` pour la saisie interactive
- [x] `VAR=${VAR:-default}` pour assigner une valeur par défaut
- [x] `VAR=$(commande)` pour la substitution de commande
- [x] `echo -e "$VAR"` pour interpréter les caractères spéciaux (ex: `\n`)
- [x] `cat << EOF | sudo tee /chemin/fichier` pour modifier des fichiers système
- [x] `sudo systemctl restart service` pour redémarrer un service
- [x] `cat << EOF_SUMMARY` pour afficher un résumé formaté
- [x] `cd` pour la navigation entre les dossiers

---

## Notes de Session

*(Historique des sessions de mentorat)*

**2026-02-09** :
- Création du fichier CLAUDE.md
- Configuration ProxMox complète : utilisateur terraform@pve, rôle TerraformProv, template Ubuntu 24.04 (ID 9000)
- Documentation rédigée dans docs/setup-proxmox.md
- Configuration Terraform complète : 4 VMs (gitlab, k3s-master, 2 workers)
- Génération automatique de l'inventaire Ansible via local_file
- terraform apply réussi, VMs déployées
- Documentation terraform/README.md complétée (prérequis, variables, usage, outputs)
- Prochaine étape : playbooks Ansible

**2026-02-10** :
- Réflexion sur la sécurisation des credentials Ansible (vault vs clés SSH)
- Issue #10 : Injection de clés SSH via Terraform/cloud-init
  - Génération paire de clés ED25519
  - Variable sshkey dans Terraform
  - Test de connexion SSH sans mot de passe validé
  - Documentation terraform.tfvars.example créée
- Structure Ansible complétée :
  - ansible.cfg avec private_key_file et privilege_escalation
  - Inventaire généré par Terraform (sans mot de passe)
  - Test ansible ping réussi sur les 4 VMs
- Playbook update-servers.yml créé et testé :
  - apt update/upgrade avec cache_valid_time
  - Reboot conditionnel si /var/run/reboot-required existe
- Playbook cleanup.yml créé et testé :
  - Nettoyage cache apt et autoremove
  - Rotation logs journalctl (vacuum-time)
  - Suppression fichiers temporaires (find -amin)
- Playbook install-docker.yml créé et testé :
  - Installation via script officiel get.docker.com
  - Module shell avec pipe (curl | bash)
  - Paramètre creates pour idempotence
  - Module service pour démarrage automatique
  - Déployé sur les 4 VMs, idempotence validée
- Playbook setup-motd.yml créé et testé :
  - Template Jinja2 avec variables dynamiques
  - Conditionnels {% if %} avec group_names
  - Filtres format() pour alignement printf
  - MOTD personnalisé par type de serveur (Main Server vs K3S Node)
  - Déployé sur les 4 VMs
- Issue #5 terminée : tous les playbooks Ansible créés
- Issue #6 terminée : DNS local avec BIND9
  - Templates Jinja2 créés : db.zone.j2, named.conf.local.j2, named.conf.options.j2
  - Playbook setup-bind9.yml avec 2 plays :
    - Play 1 (main_srv) : Installation et configuration serveur BIND9
    - Play 2 (k3s) : Configuration clients DNS
  - Handlers pour redémarrage conditionnel de BIND9
  - Accès dynamique aux IPs via hostvars[groups['main_srv'][0]]['ansible_host']
  - systemd-resolved désactivé sur toutes les VMs
  - Idempotence validée (changed=0 à la 2e exécution)
  - Documentation docs/setup-dns.md créée
  - ansible/README.md mis à jour avec setup-bind9.yml

**2026-02-11** :
- Issue #15 créée et résolue : Bug BIND9 ne redémarre pas
  - Problème : handlers s'exécutent à la fin du play, mais play échoue avant
  - Solution : restart explicite de BIND9 avant la vérification DNS
  - Concept appris : différence handlers vs restart explicite
- Issue #14 terminée : Installation GitLab CE
  - Playbook setup-gitlab.yml créé avec sections :
    - Vérification Docker (prérequis)
    - Swap 5GB (fallocate, mkswap, swapon, fstab)
    - Certificat SSL auto-signé avec SAN
    - Installation GitLab CE avec async/poll
    - Configuration Registry Docker (port 5050)
    - Récupération mot de passe root initial
    - Installation et registration GitLab Runner
    - Distribution certificat SSL aux nœuds K3S (fetch + copy + update-ca-certificates)
  - Documentation créée :
    - docs/setup-gitlab.md (prérequis, procédure SSL, usage, vérification)
    - ansible/README.md mis à jour avec setup-gitlab.yml
  - Concepts appris :
    - remote_src: yes pour copier fichiers sur machine distante
    - lineinfile avec regexp pour remplacer lignes
    - async/poll pour tâches longues
    - openssl avec -addext pour SAN
    - gitlab-runner register avec --tls-ca-file
    - Module fetch pour télécharger des fichiers depuis les hôtes distants
    - update-ca-certificates pour ajouter des certificats au trust store
- Issue #18 terminée : Dockerfile pour l'API
  - Dockerfile créé avec python:3.8-slim
  - Utilisateur non-root (appuser)
  - Optimisation layers (pip install avant COPY du code)
  - .dockerignore configuré (tests, docs, __pycache__)
- Issue #20 terminée : Amélioration de l'inventaire Ansible
  - Amélioration de l'output généré par Terraform

**2026-02-12** :
- Issue #22 terminée : Installation cluster K3S
  - Playbook setup-k3s.yml créé
  - Installation K3S master (server) et 2 workers (agents)
  - Récupération token et kubeconfig
  - Labels des nodes configurés
  - Test de communication inter-nodes validé
  - Documentation créée :
    - docs/setup-k3s.md (architecture, prérequis, usage, commandes kubectl)
    - ansible/README.md mis à jour avec setup-k3s.yml
- Issue #23 terminée : Création automatique repository GitLab
  - Playbook setup-repository.yml créé avec 2 plays :
    - Play 1 (main_srv) : Configuration GitLab (clé SSH, création projet)
    - Play 2 (localhost) : Clone, copie API, commit et push
  - Utilisation gitlab-rails runner (sans API token)
  - Clé SSH configurable via variable ssh_key_name
  - GIT_SSH_COMMAND avec -o StrictHostKeyChecking=no
  - lookup('file') pour lire la clé publique dynamiquement
  - Concaténation Jinja2 avec ~ apprise
  - Idempotence via vérification empty_repo? et hostvars cross-play

**2026-02-13** :
- Issue #27 terminée : Validation et raffinement des manifests Kubernetes
  - Compréhension approfondie de la distinction entre `port`, `targetPort`, et `nodePort` dans un Service Kubernetes de type NodePort.
  - Maîtrise de la plage de ports autorisée pour les `nodePort`s.
  - Mise à jour du `README.md` du dossier `kubernetes`.

**2026-02-14** :
- Débogage avancé du playbook Ansible `setup-repository.yml` :
  - Isoler une erreur en séparant les tâches.
  - Confirmer la syntaxe requise (`variables:`) vs celle supportée par la version du module.
  - Identifier la cause racine d'une erreur API 404 : violation des contraintes sur les variables masquées (`masked: true`) qui doivent être sur une seule ligne.
- Création du pipeline CI/CD complet (`.gitlab-ci.yml`) :
  - Stage `lint` avec Hadolint pour valider le Dockerfile.
  - Stage `build` avec Kaniko pour builder et pusher l'image de l'API vers le registry GitLab.
  - Stage `deploy` avec `kubectl` pour déployer l'application sur le cluster K3S, incluant la gestion du Kubeconfig via une variable CI/CD.
- Documentation de la configuration et de la structure du pipeline CI/CD dans `docs/pipeline-cicd.md`.

**2026-02-15** :
- **Achèvement de l'Issue #30 : Paramétrage complet de l'infrastructure.**
- Centralisation des variables globales dans `ansible/group_vars/all.yaml`.
- Refactoring complet des playbooks Ansible pour utiliser les variables centralisées.
- Création de templates Jinja2 pour les manifests Kubernetes.
- **Création du script d'orchestration `deploy.sh` :**
  - Gestion de configuration (`config.env`) et saisie interactive.
  - Génération dynamique des fichiers de variables pour Terraform et Ansible.
  - Exécution séquentielle de `terraform apply` et des playbooks Ansible.
  - Communication inter-outils (output Terraform -> variable Bash -> config DNS).
  - Configuration du DNS local et récupération du mot de passe GitLab.
  - Affichage d'un résumé final.
