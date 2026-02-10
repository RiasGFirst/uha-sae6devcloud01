# UHA SAE6.DEVCLOUD.01 | TERRAFORM

## Prerequis
- Proxmox sur une machine physique : [Setup Proxmox](../docs/setup-proxmox.md)
- Installer terraform
    - Debian/Ubuntu : `apt install terraform`
- Creer une clef SSH: `ssh-keygen -t ed25519 -C "SAE6.DEVCLOUD.01"`

## Installation
- Creer le fichier: `terraform.tfvars`

| NOM | DESCRIPTION | DEFAUT |
|-----|-------------|--------|
| pm_user | Nom d'utilisateur pour l'API Proxmox | terraform@pve |
| ciuser | Nom d'utilisateur qui sera configurer dans la VM | root |
| storage_pool | Pool de stockage utiliser pour les VM | local-lvm |
| template_name | Template de VM utilisé | tpl-ubuntu2404 |
| target_node | Node PVE utiliser pour le deploiement | pve |
| cipassword | Mot de passe de l'utilisateur pour la VM | - |
| sshkey | Clef SSH publique utilisé pour SSH dans la VM | - |
| pm_api_url | URL de l'API de Proxmox | - |
| pm_password | Mot de passe du compte pour l'API Proxmox | - |
| vms | JSON des VMs a déployer | - |


## Getting Started
Pour demarrer le terraform
```
terraform init
terraform plan -out tplan.tfplan
terraform apply 'tplan.tfplan'
```

## Outputs
- Fichier `inventory.ini` dans le dossier `ansible/`
- Output ansible inventory dans le terminal
- Output nom d'hotes et IP associées 