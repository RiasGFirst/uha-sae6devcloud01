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

## Creation utilisateur
- Accéder au [PVE](https://10.129.4.37:8006) et a son Shell
- Creer le Role TerraformProv avec la commande:
  - `pveum role add TerraformProv -privs "Datastore.AllocateSpace Datastore.AllocateTemplate Datastore.Audit Pool.Allocate Pool.Audit Sys.Audit Sys.Console Sys.Modify VM.Allocate VM.Audit VM.Clone VM.Config.CDROM VM.Config.Cloudinit VM.Config.CPU VM.Config.Disk VM.Config.HWType VM.Config.Memory VM.Config.Network VM.Config.Options VM.Migrate VM.PowerMgmt SDN.Use"`
- Ensuite creons l'utilisateur:
  - `pveum user add terraform@pve --password <password>`
- Ajouter le nouvelle utilisateur au Role TerraformProv:
  - `pveum aclmod / -user terraform@pve -role TerraformProv`

## Creation de la template
Nous suivrons le tuto [GitHub Gist](https://gist.github.com/reluce/797515dc8b906eb07f54393a119df9a7)

- `apt update -y && apt install libguestfs-tools -y`
- `wget https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img`
- `virt-customize -a noble-server-cloudimg-amd64.img --install qemu-guest-agent`
- Mettre le mot de passe root: `nano password_root.txt`
- `virt-customize -a noble-server-cloudimg-amd64.img --root-password file:password_root.txt`
- `virt-customize -a noble-server-cloudimg-amd64.img --update`
- `qm create 9000 --name "tpl-ubuntu2404" --memory 2048 --cores 2 --net0 virtio,bridge=vmbr0`
- `qm importdisk 9000 noble-server-cloudimg-amd64.img local-lvm`
- `qm set 9000 --scsihw virtio-scsi-pci --scsi0 local-lvm:vm-9000-disk-0`
- `qm set 9000 --boot c --bootdisk scsi0`
- `qm set 9000 --ide2 local-lvm:cloudinit`
- `qm set 9000 --agent enabled=1`
- Ajouter graphiquement le serial0 vga
- Upgrade le stockage de 3.5Go a 8Go
- Connecter vous dessus et activer le SSH
  - `nano /etc/ssh/sshd_config`
    - `PermitRootLogin yes`
    - `PasswordAuthentication yes`
- `qm template 9000`
- `rm password_root.txt`