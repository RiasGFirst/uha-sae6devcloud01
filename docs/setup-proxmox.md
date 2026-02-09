# Documentation Proxmox

## Prérequis
- Télécharger l'ISO de ProxMox 9.1.1 sur [proxmox.com](https://proxmox.com/en/downloads)
- Flash une clef USB à l'aide de Balena Etcher

## Installation
- Boot sur la clef USB (F12)
- Suivre l'installation graphique 
- Config le network en 10.129.4.37/23 avec la GW 10.129.4.1
- Configuration d'un mot de passe dummy (changer par la suite)
- Stockage local-lvm et local par défaut

## Configuration post-installation
- Accéder au [PVE](https://10.129.4.37:8006)
- Dans les paramètres utilisateur > Password
- Modifier les repositories pour les mises à jour :
  - Se rendre dans Node > Repositories
  - Désactiver les repos Entreprise
  - Ajouter pve-no-subscription
- Accéder au Shell et faire `apt update`

