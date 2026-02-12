# Documentation Gitlab Repository

## Description
Ce playbook [setup-repository.yml](../ansible/playbooks/setup-repository.yml) permet d'ajouter une clef SSH customisable, creer un repository sur Gitlab ainsi que push automatiquement dessus.

## Prérequis
- Installer Gitlab [Documentation](setup-gitlab.md)
- Modifier son DNS pour utiliser le DNS creer sur le serveur Gitlab pour le domaine `mtrag.lan`

## Usage
- `ansible-playbook playbooks/setup-repository.yml`

La clef SSH par defaut utilisé se nomme : id_gitlabsae

## Vérification
- Verifier si un repository est present et que le projet est dessus : `https://gitlab.mtrag.lan/root/api-xhz7q`