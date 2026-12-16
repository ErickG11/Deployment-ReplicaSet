#!/usr/bin/env bash
# Ejecuta cada escenario y guarda la salida en evidencias/NN-nombre.txt
set -uo pipefail
mkdir -p evidencias
export NS=grafana

paso() {
  local archivo="evidencias/$1.txt"; shift
  : > "$archivo"
  for c in "$@"; do
    { echo "\$ $c"; eval "$c" 2>&1; echo; } | tee -a "$archivo"
  done
}

paso 00-entorno \
  "kubectl get nodes -o wide" \
  "kubectl version"

paso 01-despliegue \
  "kubectl apply -f k8s/namespace.yaml" \
  "kubectl apply -f k8s/deployment.yaml -f k8s/service.yaml" \
  "kubectl -n $NS rollout status deployment/grafana --timeout=300s" \
  "kubectl -n $NS get deployment" \
  "kubectl -n $NS get replicaset -o wide" \
  "kubectl -n $NS get pods -o wide"

paso 02-relacion \
  "kubectl -n $NS describe deployment grafana | sed -n '1,22p'" \
  "kubectl -n $NS describe replicaset -l app=grafana | sed -n '1,14p'" \
  "kubectl -n $NS get pods -l app=grafana -o custom-columns=POD:.metadata.name,CONTROLADO_POR:.metadata.ownerReferences[0].name"

paso 03-autorreparacion \
  "kubectl -n $NS get pods -l app=grafana" \
  "POD=\$(kubectl -n $NS get pods -l app=grafana -o name | head -1); echo Eliminando \$POD; kubectl -n $NS delete \$POD --wait=false" \
  "sleep 4; kubectl -n $NS get pods -l app=grafana" \
  "kubectl -n $NS rollout status deployment/grafana --timeout=300s" \
  "kubectl -n $NS get pods -l app=grafana"

paso 04-escalado \
  "kubectl -n $NS scale deployment/grafana --replicas=5" \
  "kubectl -n $NS rollout status deployment/grafana --timeout=300s" \
  "kubectl -n $NS get deployment,replicaset" \
  "kubectl -n $NS get pods -l app=grafana" \
  "kubectl -n $NS scale deployment/grafana --replicas=3" \
  "sleep 8; kubectl -n $NS get deployment,replicaset" \
  "kubectl -n $NS get pods -l app=grafana"

paso 05-actualizacion \
  "kubectl -n $NS set image deployment/grafana grafana=grafana/grafana:11.4.0" \
  "kubectl -n $NS annotate deployment/grafana kubernetes.io/change-cause='Actualizacion a Grafana 11.4.0' --overwrite" \
  "kubectl -n $NS rollout status deployment/grafana --timeout=300s" \
  "kubectl -n $NS get replicaset -o wide" \
  "kubectl -n $NS rollout history deployment/grafana"

paso 06-falla-y-rollback \
  "kubectl -n $NS set image deployment/grafana grafana=grafana/grafana:99.99.99" \
  "kubectl -n $NS annotate deployment/grafana kubernetes.io/change-cause='Imagen inexistente 99.99.99' --overwrite" \
  "sleep 30; kubectl -n $NS get pods -l app=grafana" \
  "kubectl -n $NS get deployment,replicaset" \
  "kubectl -n $NS rollout history deployment/grafana" \
  "kubectl -n $NS rollout undo deployment/grafana" \
  "kubectl -n $NS rollout status deployment/grafana --timeout=300s" \
  "kubectl -n $NS get deployment,replicaset" \
  "kubectl -n $NS get pods -l app=grafana" \
  "kubectl -n $NS rollout history deployment/grafana"

paso 07-exposicion \
  "kubectl -n $NS get service grafana -o wide" \
  "kubectl -n $NS get endpoints grafana" \
  "kubectl -n $NS describe service grafana | sed -n '1,18p'" \
  "curl -s http://localhost:30300/api/health"
