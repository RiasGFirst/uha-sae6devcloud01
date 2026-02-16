#!/bin/bash
set -e

# Charger les variables d'environnement si le fichier existe
if [ -f "config.env" ]; then
  source config.env
fi

# DEMANDE DES VARIABLES POUR ANSIBLE
echo "### Configuration des variables Ansible ###"

# SSH Key Gitlab
while [ -z "$SSHKEY_GITLAB" ]; do
  read -p "Quel est le nom de la clé SSH pour Gitlab ? : " SSHKEY_GITLAB
done

# Domaine
DOMAIN=${DOMAIN:-"mtrag.lan"}
while [ -z "$DOMAIN" ]; do
  read -p "Quel est le domaine souhaité ? : " DOMAIN
done

# Nom d'hôte Gitlab
GITLAB_HOSTNAME=${GITLAB_HOSTNAME:-"uha-gitlab"}
while [ -z "$GITLAB_HOSTNAME" ]; do
  read -p "Quel est le nom d'hôte Gitlab ? : " GITLAB_HOSTNAME
done

# Nom d'hôte K3S Master
K3S_MASTER_HOSTNAME=${K3S_MASTER_HOSTNAME:-"uha-k3s-master"}
while [ -z "$K3S_MASTER_HOSTNAME" ]; do
  read -p "Quel est le nom d'hôte du Master K3S ? (doit contenir 'master') : " K3S_MASTER_HOSTNAME
done

# Noms d'hôtes K3S Workers
K3S_WORKER_HOSTNAMES=${K3S_WORKER_HOSTNAMES:-"uha-k3s-worker1 uha-k3s-worker2"}
while [ -z "$K3S_WORKER_HOSTNAMES" ]; do
  read -p "Quels sont les noms d'hôtes des Workers K3S ? (séparés par un espace) : " K3S_WORKER_HOSTNAMES
done

# URL du registre
REGISTRY_URL="$GITLAB_HOSTNAME.$DOMAIN:5050"

# DEMANDE DES VARIABLES POUR TERRAFORM
echo "### Configuration des variables Terraform ###"

# SSH Key VM
while [ -z "$SSHKEY_VM" ]; do
  read -p "Quel est le nom de la clé SSH pour la VM ? : " SSHKEY_VM
done
SSHKEY_VM_CONTENT=$(cat ~/.ssh/$SSHKEY_VM.pub)

# IP du ProxMox
while [ -z "$IP_INPUT" ]; do
  read -p "Quelle est l'IP du ProxMox PVE ? : " IP_INPUT
done
PM_API_URL="https://$IP_INPUT:8006/api2/json"

# Mot de passe utilisateur Terraform
while [ -z "$PM_PASSWORD" ]; do
  read -p "Quel est le mot de passe de l'utilisateur Terraform ? : " PM_PASSWORD
done

# Mot de passe pour la VM
while [ -z "$CIPASSWORD" ]; do
  read -p "Quel est le mot de passe de la VM ? : " CIPASSWORD
done

# CREATION DES FICHIERS DE CONFIGURATION

echo "### Création du fichier de variables Ansible ###"
cat << EOF > ansible/group_vars/all.yaml
domain: $DOMAIN
gitlab_hostname: $GITLAB_HOSTNAME
k3s_master_hostname: $K3S_MASTER_HOSTNAME
k3s_worker_hostnames:
EOF

# Ajout des workers K3S dans le fichier
for worker in $K3S_WORKER_HOSTNAMES; do
  echo "  - $worker" >> ansible/group_vars/all.yaml
done

# Variables supplémentaires
cat << EOF >> ansible/group_vars/all.yaml
registry_url: $REGISTRY_URL
project_name: api-xhz7q
ssh_key_name: $SSHKEY_GITLAB
EOF

echo "### Création du fichier terraform.tfvars ###"

# Construction de la configuration des VMs en HCL
VMS_HCL="vms = {\n"

# 1. VM Gitlab
VMS_HCL+="  \"${GITLAB_HOSTNAME}\" = {\n"
VMS_HCL+="    vmid      = 100\n"
VMS_HCL+="    cores     = 4\n"
VMS_HCL+="    memory    = 8192\n"
VMS_HCL+="    disk_size = 35\n"
VMS_HCL+="    type      = \"main-srv\"\n"
VMS_HCL+="  },\n"

# 2. VM K3S Master
VMS_HCL+="  \"${K3S_MASTER_HOSTNAME}\" = {\n"
VMS_HCL+="    vmid      = 101\n"
VMS_HCL+="    cores     = 2\n"
VMS_HCL+="    memory    = 4096\n"
VMS_HCL+="    disk_size = 20\n"
VMS_HCL+="    type      = \"k3s\"\n"
VMS_HCL+="  },\n"

# 3. VMs K3S Workers (boucle)
WORKER_VMID=102
for worker in $K3S_WORKER_HOSTNAMES; do
  VMS_HCL+="  \"${worker}\" = {\n"
  VMS_HCL+="    vmid      = ${WORKER_VMID}\n"
  VMS_HCL+="    cores     = 2\n"
  VMS_HCL+="    memory    = 2048\n"
  VMS_HCL+="    disk_size = 30\n"
  VMS_HCL+="    type      = \"k3s\"\n"
  VMS_HCL+="  },\n"
  WORKER_VMID=$((WORKER_VMID + 1))
done
VMS_HCL+="}"

# Écriture de la configuration Terraform dans le fichier
cat << EOF > terraform/terraform.tfvars
pm_api_url      = "$PM_API_URL"
pm_password     = "$PM_PASSWORD"
cipassword      = "$CIPASSWORD"
sshkey          = "$SSHKEY_VM_CONTENT"
gitlab_hostname = "$GITLAB_HOSTNAME"
EOF

# Ajouter les VMs dans terraform.tfvars
echo -e "$VMS_HCL" >> terraform/terraform.tfvars

# SUPRESSION DES KNOWN HOSTS
rm -f ~/.ssh/known_hosts*

# APPLICATION DES MODIFICATIONS AVEC TERRAFORM
echo "### Application Terraform ###"
cd terraform/
terraform apply -auto-approve

# Récupération de l'IP de Gitlab
GITLAB_IP=$(terraform output -raw gitlab_ip)

# Configuration DNS
echo "### Mise à jour de la configuration DNS ###"
cat << EOF | sudo tee /etc/systemd/resolved.conf
[Resolve]
DNS=$GITLAB_IP
Domains=~$DOMAIN
EOF
sudo systemctl restart systemd-resolved.service

# INSTALLATION ET CONFIGURATION AVEC ANSIBLE
echo "### Installation et configuration avec Ansible ###"
cd ..
cd ansible/

# Créer un environnement virtuel pour Ansible si nécessaire
if [ ! -f .venv/bin/ansible ]; then
  python3 -m venv .venv
fi
source .venv/bin/activate
pip install ansible

# Test de la connexion Ansible
ansible all -m ping

# Lancer les playbooks Ansible
ansible-playbook playbooks/update-servers.yml
ansible-playbook playbooks/setup-motd.yml
ansible-playbook playbooks/install-docker.yml
ansible-playbook playbooks/setup-bind9.yml
sudo systemctl restart systemd-resolved.service

# Configuration finale de Gitlab et K3S
ansible-playbook playbooks/setup-gitlab.yml
GITLAB_ROOT_PASSWORD=$(cat config/gitlab_root_password.txt)

ansible-playbook playbooks/setup-k3s.yml
ansible-playbook playbooks/setup-repository.yml

cd ..

echo "Waiting for the CI/CD pipeline to be finished"
sleep 120

# Récapitulatif
cat << EOF_SUMMARY
### Récapitulatif ###
GITLAB URL: https://$GITLAB_HOSTNAME.$DOMAIN
GITLAB USER: root
GITLAB PASSWORD: $GITLAB_ROOT_PASSWORD
URL DE L'API K3S: $K3S_MASTER_HOSTNAME.$DOMAIN:31000/addresses
EOF_SUMMARY
