# UHA SAE6.DEVCLOUD.01 | ANSIBLE

## Prerequis
- Deployer toutes les VMs nécessaire : [Terraform](../terraform/README.md)
- Creer un venv python : `python -m venv .venv && source .venv/bin/activate`
- Installer ansible : `pip install ansible`

## Structure
```
uha-sae6devcloud01/
└──ansible/
    ├── playbooks/
    ├── templates/
    ├── ansible.cfg
    └── inventory.ini
```

- **ansible/** : Contient les fichiers de configurations d'Ansible ainsi que toutes les configurations de serveurs
- **ansible/ansible.cfg** : Configuration de Ansible
- **ansible/inventory.ini** : Inventaire dynamique de ansible
- **ansible/playbooks/** : Dossiers où l'on peux trouver les playbooks ansible 
- **ansible/templates/** : Dossiers pour les templates Jinja2

## Configuration
- Créer le fichier `ansible.cfg` dans `ansible/`
```
[defaults]
inventory = inventory.ini
host_key_checking = False
interpreter_python = auto_silent
private_key_file = <YOUR SSH PRIVATE KEY FILE>

[privilege_escalation]
become = true
```
- Le fichier `inventory.ini` est créé automatiquement par terraform

## Playbooks

| Nom | Description | Hosts |
|-----|-------------|----------|
| update-servers.yml | Playbook de mise à jour des serveurs | all |
| cleanup.yml | Playbook de nettoyage systeme | all |
| setup-motd.yml | Playbook pour mettre un MOTD customiser | all |
| install-docker.yml | Playbook pour installer Docker | all |
| setup-bind9.yml | Playbook pour installer le service Bind9 et configurer les clients DNS | main_srv + k3s |
| setup-gitlab.yml | Playbook pour installer et configurer GitLab et GitLab Runner ainsi que la copie du SSL sur les serveurs K3S | main_srv + k3s |
| setup-k3s.yml | Playbook pour creer et mettre en place le cluster K3S | k3s + localhost |
| setup-repository.yml | Playbook pour ajouter une clef SSH et configurer et push dans un repository sur Gitlab | main_srv + local |

## Usage

```
ansible all -m ping
ansible-playbook playbooks/update-servers.yml
ansible-playbook playbooks/setup-motd.yml
ansible-playbook playbooks/install-docker.yml
ansible-playbook playbooks/setup-bind9.yml
ansible-playbook playbooks/setup-gitlab.yml
ansible-playbook playbooks/setup-k3s.yml
ansible-playbook playbooks/setup-repository.yml
ansible-playbook playbooks/cleanup.yml
```