# Guide de deploiement

## Description
Le script [deploy.sh](../deploy.sh) permet de demarrer tout deployé de maniere automatique en demandant les variables d'environnement.

## Prérequis
Vous devez installer kubectl sur votre machine local.

```
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
chmod +x ./kubectl
sudo mv ./kubectl /usr/local/bin/kubectl
```

## Explication des variables configurable

| Nom | Description | Valeur par defaut | Exemple |
|-----|-------------|-------------------|---------|
| SSHKEY_GITLAB | La clef ssh qui sera utilisé pour Gitlab | - | id_gitlabsae |
| DOMAIN | Le domaine voulu pour le projet | mtrag.lan | mtrag.lan |
| GITLAB_HOSTNAME | Le hostname utilisé pour le serveur Gitlab | uha-gitlab | uha-gitlab |
| K3S_MASTER_HOSTNAME | Le hostname pour le serveur master du cluster K3S | uha-k3s-master | uha-k3s-master |
| K3S_WORKER_HOSTNAMES | Les hostnames des Worker du cluster K3S | uha-k3s-worker1 uha-k3s-worker2 | uha-k3s-worker1 uha-k3s-worker2 |
| IP_INPUT | L'IP de votre proxmox | - | 10.129.4.37 |
| PM_PASSWORD | Le mot de passe de votre compte proxmox `terraform` | - | azerty |
| CIPASSWORD | Le mot de passe de votre utilisateur Root de vos VM | - | azertyuiop |

## Utilisation

Copier le fichier `config.env.example` vers `config.env` et le remplir

Puis executer le script `deploy.sh`

## Troubleshooting

### 1. Erreur `404 Variable Not Found` avec Ansible lors de la création de variables CI/CD

-   **Problème :** En essayant de créer une variable `KUBECONFIG` avec `masked: true` dans GitLab via le
    module `gitlab_project_variable`, le playbook échoue avec une erreur `404`.
-   **Cause :** Les variables masquées (`masked: true`) dans GitLab doivent être sur une **seule ligne**
    Le contenu du `kubeconfig` est multi-lignes.
-   **Solution :** Ne pas masquer les variables multi-lignes. Supprimer l'option `masked: true` pour la
    variable `KUBECONFIG`.

### 2. Erreur `Unsupported value for raw output` avec Terraform

-   **Problème :** La commande `terraform output -raw gitlab_ip` échoue en disant que la valeur est un "objet".
-   **Cause :** L'option `-raw` ne fonctionne qu'avec des types simples (chaîne, nombre). L'output Terraform était défini comme un objet (`{ gitlab_host = "..." }`).
-   **Solution :** Modifier la définition de l'output dans `main.tf` pour qu'il renvoie directement la chaîne de caractères de l'IP :
    ```
    output "gitlab_ip" {
    value = proxmox_vm_qemu.vms[var.gitlab_hostname].default_ipv4_address
    }
    ```

### 3. Erreur `'commande introuvable'` lors de la lecture de `config.env`

-   **Problème :** Le script `deploy.sh` échoue avec `k3s-worker2: commande introuvable`.
-   **Cause :** La ligne `K3S_WORKER_HOSTNAMES=k3s-worker1 k3s-worker2` est interprétée comme une
    assignation (`K3S_WORKER_HOSTNAMES=k3s-worker1`) suivie d'une commande (`k3s-worker2`).
-   **Solution :** Mettre la valeur entre guillemets pour qu'elle soit interprétée comme une seule chaîne de caractères : `K3S_WORKER_HOSTNAMES="k3s-worker1 k3s-worker2"`.