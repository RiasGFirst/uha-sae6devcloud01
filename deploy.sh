#!/bin/bash
set -e

# ==============================================================================
# CONFIGURATION VISUELLE
# ==============================================================================
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

# ==============================================================================
# FONCTIONS UTILITAIRES
# ==============================================================================

function show_banner() {
    clear
    echo -e "${CYAN}"
    echo "   _____          ______   __       _____  ________      __ "
    echo "  / ____|   /\   |  ____| / /      |  __ \|  ____\ \    / / "
    echo " | (___    /  \  | |__   / /_      | |  | | |__   \ \  / /  "
    echo "  \___ \  / /\ \ |  __| | '_ \     | |  | |  __|   \ \/ /   "
    echo "  ____) |/ ____ \| |____| (_) |    | |__| | |____   \  /    "
    echo " |_____//_/    \_\______|\___/     |_____/|______|   \/     "
    echo -e "${NC}"
    echo -e "      ${BOLD}SAE6.DEVCLOUD.01 | AUTOMATED DEPLOYMENT${NC}"
    echo -e "      ${BLUE}========================================${NC}\n"
}

function log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
function log_success() { echo -e "${GREEN}[OK]${NC} $1"; }
function log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
function section_title() { 
    echo -e "\n${BOLD}${CYAN}>>> $1${NC}"
    echo -e "${CYAN}--------------------------------------------------${NC}"
}

function spinner() {
    local pid=$1
    local delay=0.1
    local spinstr='|/-\'
    echo -ne "  "
    while [ "$(ps a | awk '{print $1}' | grep $pid)" ]; do
        local temp=${spinstr#?}
        printf " [%c]  " "$spinstr"
        local spinstr=$temp${spinstr%"$temp"}
        sleep $delay
        printf "\b\b\b\b\b\b"
    done
    printf "    \b\b\b\b"
}

function ask_var() {
    local prompt="$1"
    local var_name="$2"
    local default="$3"
    local input

    if [ -n "${!var_name}" ]; then return; fi

    if [ -n "$default" ]; then
        echo -ne "${YELLOW}?${NC} $prompt [${CYAN}$default${NC}]: "
        read input
        export $var_name="${input:-$default}"
    else
        while [ -z "${!var_name}" ]; do
            echo -ne "${YELLOW}?${NC} $prompt: "
            read input
            export $var_name="$input"
        done
    fi
}

function generate_ansible_config() {
    log_info "Génération du fichier ansible/group_vars/all.yaml..."
    REGISTRY_URL="$GITLAB_HOSTNAME.$DOMAIN:5050"
    
    cat << EOF > ansible/group_vars/all.yaml
domain: $DOMAIN
gitlab_hostname: $GITLAB_HOSTNAME
k3s_master_hostname: $K3S_MASTER_HOSTNAME
k3s_worker_hostnames:
EOF
    for worker in $K3S_WORKER_HOSTNAMES; do
      echo "  - $worker" >> ansible/group_vars/all.yaml
    done
    cat << EOF >> ansible/group_vars/all.yaml
registry_url: $REGISTRY_URL
project_name: api-xhz7q
ssh_key_name: $SSHKEY_GITLAB
EOF
    log_success "Configuration Ansible générée."
}

function run_playbook() {
    local playbook=$1
    echo -ne "   Exécution de ${BOLD}$playbook${NC} ... "
    # On ajoute un pipe pour capturer les erreurs si besoin, mais on reste simple ici
    ansible-playbook playbooks/$playbook > ansible_log.txt 2>&1 &
    spinner $!
    if [ $? -eq 0 ]; then 
        echo -e "${GREEN}OK${NC}"
    else 
        echo -e "${RED}ERREUR${NC}"
        echo -e "${RED}--> Voir ansible/ansible_log.txt pour le détail de l'erreur.${NC}"
        exit 1
    fi
}

# ==============================================================================
# DÉBUT DU SCRIPT
# ==============================================================================

show_banner

if [ -f "config.env" ]; then
    source config.env
fi

echo -e "Veuillez choisir le mode de déploiement :"
echo -e "   ${BOLD}1)${NC} Déploiement COMPLET (Destroy + Apply + Ansible)"
echo -e "   ${BOLD}2)${NC} Mise à jour / Réparation (Ansible sur infra existante)"
echo ""
read -p "Votre choix (1 ou 2) : " DEPLOY_MODE

if [[ "$DEPLOY_MODE" != "1" && "$DEPLOY_MODE" != "2" ]]; then
    echo -e "${RED}[ERREUR] Choix invalide.${NC}"
    exit 1
fi

# ==============================================================================
# MODE 1 : INFRASTRUCTURE + CONFIGURATION
# ==============================================================================
if [ "$DEPLOY_MODE" == "1" ]; then
    section_title "Mode 1 : Collecte des informations"

    # 1. Variables Communes (Ansible)
    ask_var "Nom de domaine" "DOMAIN" "mtrag.lan"
    ask_var "Hostname Gitlab" "GITLAB_HOSTNAME" "uha-gitlab"
    ask_var "Hostname K3S Master" "K3S_MASTER_HOSTNAME" "uha-k3s-master"
    ask_var "Hostnames K3S Workers" "K3S_WORKER_HOSTNAMES" "uha-k3s-worker1 uha-k3s-worker2"
    ask_var "Nom de la clé SSH Gitlab" "SSHKEY_GITLAB"

    # 2. Variables Infrastructure (Terraform)
    echo -e "\n${BOLD}--- Configuration Proxmox / Terraform ---${NC}"
    ask_var "Nom de la clé SSH pour les VMs" "SSHKEY_VM"
    SSHKEY_VM_CONTENT=$(cat ~/.ssh/$SSHKEY_VM.pub 2>/dev/null)
    if [ -z "$SSHKEY_VM_CONTENT" ]; then
        echo -e "${RED}[ERREUR] Clé publique ~/.ssh/$SSHKEY_VM.pub introuvable.${NC}"
        exit 1
    fi

    ask_var "IP du ProxMox PVE" "IP_INPUT"
    PM_API_URL="https://$IP_INPUT:8006/api2/json"
    ask_var "Mot de passe utilisateur Terraform" "PM_PASSWORD"
    ask_var "Mot de passe CloudInit VMs" "CIPASSWORD"

    # --------------------------------------------------------------------------
    # NETTOYAGE & DESTRUCTION
    # --------------------------------------------------------------------------
    section_title "Reset de l'environnement"
    
    log_info "Nettoyage du dossier ansible/config/..."
    if [ -d "ansible/config" ]; then
        find ansible/config/ -type f -not -name '.gitkeep' -delete
        log_success "Dossier ansible/config/ nettoyé."
    fi

    log_warn "⚠️  Lancement de TERRAFORM DESTROY..."
    cd terraform/
    # Init silencieux pour charger les plugins si nécessaire
    terraform init > /dev/null 2>&1
    if terraform destroy -auto-approve; then
        log_success "Infrastructure précédente détruite."
    else
        log_warn "Terraform Destroy a échoué ou n'avait rien à détruire."
    fi
    cd ..

    # --------------------------------------------------------------------------
    # GÉNÉRATION & DÉPLOIEMENT
    # --------------------------------------------------------------------------
    section_title "Génération des configurations"
    generate_ansible_config
    
    log_info "Génération de terraform.tfvars..."
    VMS_HCL="vms = {\n"
    VMS_HCL+="  \"${GITLAB_HOSTNAME}\" = { vmid = 100, cores = 4, memory = 8192, disk_size = 35, type = \"main-srv\" },\n"
    VMS_HCL+="  \"${K3S_MASTER_HOSTNAME}\" = { vmid = 101, cores = 2, memory = 4096, disk_size = 20, type = \"k3s\" },\n"
    WORKER_VMID=102
    for worker in $K3S_WORKER_HOSTNAMES; do
      VMS_HCL+="  \"${worker}\" = { vmid = ${WORKER_VMID}, cores = 2, memory = 2048, disk_size = 30, type = \"k3s\" },\n"
      WORKER_VMID=$((WORKER_VMID + 1))
    done
    VMS_HCL+="}"

    cat << EOF > terraform/terraform.tfvars
pm_api_url      = "$PM_API_URL"
pm_password     = "$PM_PASSWORD"
cipassword      = "$CIPASSWORD"
sshkey          = "$SSHKEY_VM_CONTENT"
gitlab_hostname = "$GITLAB_HOSTNAME"
EOF
    echo -e "$VMS_HCL" >> terraform/terraform.tfvars
    log_success "Fichiers Terraform générés."

    # Exécution Terraform Apply
    section_title "Déploiement Infrastructure (Terraform)"
    rm -f ~/.ssh/known_hosts*
    cd terraform/
    log_info "Initialisation et Application Terraform..."
    
    if terraform apply -auto-approve; then
        GITLAB_IP=$(terraform output -raw gitlab_ip)
        log_success "Infrastructure déployée."
    else
        echo -e "${RED}[ERREUR] Terraform Apply a échoué.${NC}"
        exit 1
    fi
    cd ..

    # DNS
    log_info "Mise à jour du DNS local..."
    cat << EOF | sudo tee /etc/systemd/resolved.conf > /dev/null
[Resolve]
DNS=$GITLAB_IP
Domains=~$DOMAIN
EOF
    sudo systemctl restart systemd-resolved.service

# ==============================================================================
# MODE 2 : CONFIGURATION SEULE
# ==============================================================================
elif [ "$DEPLOY_MODE" == "2" ]; then
    section_title "Mode 2 : Vérification Configuration"
    
    # On s'assure que les hosts sont cleans si les IPs ont changé sur l'infra existante
    rm -f ~/.ssh/known_hosts*
    
    if [ ! -f "ansible/group_vars/all.yaml" ]; then
        log_warn "Fichier de configuration Ansible manquant."
        ask_var "Nom de domaine" "DOMAIN" "mtrag.lan"
        ask_var "Hostname Gitlab" "GITLAB_HOSTNAME" "uha-gitlab"
        ask_var "Hostname K3S Master" "K3S_MASTER_HOSTNAME" "uha-k3s-master"
        ask_var "Hostnames K3S Workers" "K3S_WORKER_HOSTNAMES" "uha-k3s-worker1 uha-k3s-worker2"
        ask_var "Nom de la clé SSH Gitlab" "SSHKEY_GITLAB"
        
        generate_ansible_config
    else
        log_info "Configuration existante détectée."
        GITLAB_HOSTNAME=$(grep "gitlab_hostname:" ansible/group_vars/all.yaml | cut -d' ' -f2)
        DOMAIN=$(grep "domain:" ansible/group_vars/all.yaml | cut -d' ' -f2)
        K3S_MASTER_HOSTNAME=$(grep "k3s_master_hostname:" ansible/group_vars/all.yaml | cut -d' ' -f2)
    fi
fi

# ==============================================================================
# EXÉCUTION ANSIBLE (COMMUNE AUX DEUX MODES)
# ==============================================================================
section_title "Configuration Logicielle (Ansible)"
log_info "Cette étape va installer/mettre à jour tous les composants."

cd ansible/

# Setup Python/Ansible
if [ ! -f .venv/bin/ansible ]; then
    log_info "Création de l'environnement virtuel..."
    python3 -m venv .venv
    source .venv/bin/activate
    pip install ansible > /dev/null 2>&1
else
    source .venv/bin/activate
fi

# Test Ping
log_info "Test de connexion aux serveurs..."
if ! ansible all -m ping > /dev/null 2>&1; then
     log_warn "Ping échoué. Nouvelle tentative dans 10s..."
     sleep 10
     ansible all -m ping > /dev/null 2>&1
fi

# ------------------------------------------------------------------------------
# Lancement Séquentiel des Playbooks
# ------------------------------------------------------------------------------
# On lance TOUT, même en mode 2. Ansible ne fera rien si c'est déjà fait.
# ------------------------------------------------------------------------------

run_playbook "update-servers.yml"
run_playbook "setup-motd.yml"
run_playbook "install-docker.yml"

run_playbook "setup-bind9.yml"
# Le restart DNS est nécessaire pour que la machine hôte résolve bien les noms locaux
sudo systemctl restart systemd-resolved.service

run_playbook "setup-gitlab.yml"
run_playbook "setup-k3s.yml"
run_playbook "setup-repository.yml"


cd ..

# ==============================================================================
# FIN
# ==============================================================================
section_title "Fin de déploiement"

if [ "$DEPLOY_MODE" == "1" ]; then
    log_info "Attente initialisation CI/CD (30s)..."
    sleep 90 &
    spinner $!
fi

GITLAB_PASS_FILE="ansible/config/gitlab_root_password.txt"
if [ -f "$GITLAB_PASS_FILE" ]; then
    GITLAB_ROOT_PASSWORD=$(cat $GITLAB_PASS_FILE)
else
    GITLAB_ROOT_PASSWORD="Non modifié (ou voir fichier sur serveur)"
fi

echo -e "\n${GREEN}################################################################${NC}"
echo -e "${GREEN}#                  OPÉRATION TERMINÉE                          #${NC}"
echo -e "${GREEN}################################################################${NC}"
echo -e "   URL Gitlab      : https://$GITLAB_HOSTNAME.$DOMAIN"
echo -e "   User Gitlab     : root"
echo -e "   Pass Gitlab     : $GITLAB_ROOT_PASSWORD"
echo -e "   API K3S         : $K3S_MASTER_HOSTNAME.$DOMAIN:31000/addresses"
echo ""