# Grafana en Kubernetes con Deployment y ReplicaSet

Despliegue de Grafana con un Deployment de 3 réplicas, expuesto con un Service NodePort.

## Estructura

| Ruta | Contenido |
| --- | --- |
| k8s/namespace.yaml | Namespace grafana |
| k8s/deployment.yaml | Deployment con 3 réplicas, RollingUpdate y sondas de salud |
| k8s/service.yaml | Service NodePort en el puerto 30300 |
| kind-config.yaml | Clúster local con el puerto 30300 publicado |
| scripts/demo.sh | Escenarios: despliegue, autorreparación, escalado, actualización, rollback y exposición |
| .github/workflows/demo.yml | Ejecuta todo en un clúster kind temporal |
| evidencias/ | Salida de cada escenario y capturas |

## Uso local

```bash
kind create cluster --config kind-config.yaml
kubectl apply -f k8s/
kubectl -n grafana rollout status deployment/grafana
kubectl -n grafana get deployment,replicaset,pods
```

Grafana queda en http://localhost:30300 (usuario admin, contraseña admin; pide cambiarla al entrar).

## Comandos por escenario

```bash
kubectl -n grafana scale deployment/grafana --replicas=5
kubectl -n grafana set image deployment/grafana grafana=grafana/grafana:11.4.0
kubectl -n grafana rollout history deployment/grafana
kubectl -n grafana rollout undo deployment/grafana
```
