# Documentation du Pipeline CI/CD

## Description
Cette pipeline automatise la creation de l'image docker et le deployment de l'API sur le cluster K3S précedement deployé. [Documentation K3S](./setup-k3s.md)

## Structure de la pipeline
Il y a 3 etapes:
- Stage **LINT**: Verifie si le Dockerfile comporte des failles de securité.
- Stage **BUILD**: Genere l'image docker a l'aide de KANIKO.
- Stage **DEPLOY**: Deploie l'API sur le cluster K3S en utilisant des manifest et kubectl.

## Configuration requise

### Les variables CI/CD
Pour générer la valeur à copier-coller dans la variable CI/CD `KUBECONFIG` de GitLab (variable de type 'Fichier' si possible, sinon 'Variable' non masquée) : `cat ~/.kube/config | base64 -w0`


## Note technique

- Le module ansible `gitlab_project_variable` ne peux pas mettre une variable multi-ligne en masked.

- Attention, la version du module `gitlab_project_variable` utilisée dans ce projet exige que les variables soient définies dans une liste sous le paramètre `variables:`. Elle ne supporte pas les paramètres `name:` et `value:` directement au premier niveau de la tâche.
