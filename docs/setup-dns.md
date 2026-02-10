# Documentation DNS (BIND9)

## Description
Le playbook [setup-bind9.yml](../ansible/playbooks/setup-bind9.yml) permet l'installation automatique du service Bind9 et sa configuration.

## Architecture
```
PROXMOX
├── uha-gitlab (Serveur DNS)
├── uha-k3s-master (Client DNS)
├── uha-k3s-worker1 (Client DNS)
└── uha-k3s-worker2 (Client DNS)
```

- **uha-gitlab** : On installe le service sur cette VM
- **uha-k3s-master** : Utilise le DNS de uha-gitlab
- **uha-k3s-worker1** : Utilise le DNS de uha-gitlab
- **uha-k3s-worker2** : Utilise le DNS de uha-gitlab

## Fichiers de configuration
Le systeme est dynamique avec des template Jinja2
- `db.zone.j2` : Gestion des Record DNS de la zone
- `named.conf.local.j2` : Enregistrement de la zone 
- `named.conf.options.j2` : Gestion des options pour le serveur tel que les forwarders

## Enregistrements DNS
Il y a plusieurs enregistrement DNS sur le domaine `mtrag.lan`
```
ns.mtrag.lan : A IP uha-gitlab 
gitlab.mtrag.lan : CNAME ns.mtrag.lan

<HOSTNAME VM K3S>.mtrag.lan : A IP VM
```

## Usage
- `ansible-playbook playbooks/setup-bind9.yml`

## Vérification
```
ssh root@<IP> -i <YOUR SSH PRIVATE KEY FILE>
nslookup ns.mtrag.lan
nslookup gitlab.mtrag.lan
```