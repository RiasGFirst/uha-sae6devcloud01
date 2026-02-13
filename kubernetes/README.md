# UHA SAE6.DEVCLOUD.01 | KUBERNETES

## Prerequis
- Deployer K3S : [K3S Documentation](../docs/setup-k3s.md)

## Structure
```
uha-sae6devcloud01/
└──kubernetes/
    ├── nginx-test.yml
    ├── api-deployment.yml
    └── api-service.yml
```

- **kubernetes/** : Contient les manifests nécessaire pour le projet
- **kubernetes/nginx-test.yml** : Manifest de test pour K3S
- **kubernetes/api-deployment.yml** : Manifest deployment de l'API
- **kubernetes/api-service.yml** : Manifest service de l'API

## Usage
```
kubectl apply -f kubernetes/api-deployment.yml -f kubernetes/api-service.yml
```

## Commandes utile
- Verification de l'état d'avancement du deploiment : `kubectl rollout status deployment/api-python`
- Verification des projet deployer : `kubectl get deploy`
- Verifion des logs d'un pods : `kubectl logs <PODS>`
- Verification des pods : `kubectl get pods`