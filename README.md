# UHA SAE6.DEVCLOUD.01

## Sommaire
- [Sujet de ce projet universitaire](#sujet-de-ce-projet-universitaire)
- [Architecture globale](#architecture-globale)
- [Structure du projet](#structure-du-projet)

## Sujet de ce projet universitaire

### Objectif: 
Mettre en place une infrastructure complète avec Gitlab et un cluster Kubernetes prêt pour le déploiement d'une application en production.

### Les contraintes:
- 4 VMs
- Hyperviseur: ProxMox
- Outils obligatoires: GitLab, GitLab registry, Orchestrateur

### Ce que je fais techniquement: 
La stack choisie:
- Proxmox : Hyperviseur
- Terraform : Provisionneur
- Ansible : Configurateur
- Kubernetes : Orchestrateur


## Architecture globale

| Nom | Description | Services |
|-----|-------------|----------|
| uha-gitlab | VM qui gère gitlab et les DNS | GitLab, GitLab Registry, DNS |
| uha-k3s-master | VM master K3S | Kubernetes |
| uha-k3s-worker1 | VM worker1 K3S | Kubernetes |
| uha-k3s-worker2 | VM worker2 K3S | Kubernetes |


## Structure du projet

```
uha-sae6devcloud01/
├── ansible/
├── api/
├── kubernetes/
├── terraform/
└── README.md
```

- **ansible/** : Contient les fichiers de configurations d'Ansible ainsi que toutes les configurations de serveurs
- **api/** : API à déployer dans le cluster Kubernetes
- **kubernetes/** : Fichiers de configurations Kubernetes
- **terraform/** : Fichiers de configurations Terraform

## Usage
Pour demarrer le projet veuillez suivre la documentation de deploiement [Documentation](docs/deployment-guide.md)
Le deploiement complet prend environ 30min.

```
cp config.env.example config.env
./deploy.sh
```