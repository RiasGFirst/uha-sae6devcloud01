# Documentation Gitlab

## Description
Ce playbook [setup-gitlab.yml](../ansible/playbooks/setup-gitlab.yml) configure automatiquement un serveur Gitlab et un runner associé ainsi qu'un certificat SSL.
Un registry docker est aussi deployé sur la machine.

## Prérequis
- Installer Bind9 [Documentation](setup-dns.md)
- Installer Docker sur la machine Gitlab [Playbook Docker](../ansible/playbooks/install-docker.yml)

## Procédure SSL
- Le playbook genere un certificat SSL avec un SAN : gitlab.mtrag.lan
- Il deploie le certificat sur tout les serveurs
- Il est generer dans /etc/gitlab/ssl
- Il est stocker dans le dossier ansible localement
- Il est valable 1 an

## Usage
- `ansible-playbook playbooks/setup-gitlab.yml`

Le playbook vous donnera le mot de passe root dans les logs.

## Vérification
- Verifier l'adresse `https://gitlab.mtrag.lan` pour le Gitlab
- Verifier l'adresse `https://gitlab.mtrag.lan:5050` pour le registry Docker

```
curl https://gitlab.mtrag.lan
curl https://gitlab.mtrag.lan:5050
```