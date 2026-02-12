# Documentation K3S

## Description
Ce playbook [setup-k3s.yml](../ansible/playbooks/setup-k3s.yml) configure automatiquement le cluster K3S et test de communication entre les nodes du cluster

## Architecture
```
PROXMOX
├── uha-k3s-master (MASTER)
├── uha-k3s-worker1 (WORKER)
└── uha-k3s-worker2 (WORKER)
```

- **uha-gitlab** : On installe le service sur cette VM
- **uha-k3s-master** : Utilise le DNS de uha-gitlab
- **uha-k3s-worker1** : Utilise le DNS de uha-gitlab
- **uha-k3s-worker2** : Utilise le DNS de uha-gitlab

## Prérequis
- Installer Bind9 [Documentation](setup-dns.md)
- Installer le client kubectl sur votre machine local

## Usage
- `ansible-playbook playbooks/setup-k3s.yml`
- `export KUBECONFIG=<PROJECT DIR>/ansible/config/k3s.yaml`

## Verification
- Executer `kubectl get nodes --kubeconfig <PROJECT DIR>/ansible/config/k3s.yaml`

## Commandes utile
- Verification des nodes du cluster : `kubectl get nodes`
- Verification des projet deployer : `kubectl get deploy`
- Verifion des logs : `kubectl logs <PODS>`
- Verification des pods : `kubectl get pods`