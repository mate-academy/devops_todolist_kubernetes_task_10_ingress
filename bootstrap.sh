#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

kubectl apply -f infrastructure/mysql/ns.yml
kubectl apply -f infrastructure/mysql/configMap.yml
kubectl apply -f infrastructure/mysql/secret.yml
kubectl apply -f infrastructure/mysql/service.yml
kubectl apply -f infrastructure/mysql/statefulSet.yml

kubectl apply -f infrastructure/app/ns.yml
kubectl apply -f infrastructure/app/pv.yml
kubectl apply -f infrastructure/app/pvc.yml
kubectl apply -f infrastructure/app/secret.yml
kubectl apply -f infrastructure/app/configMap.yml
kubectl apply -f infrastructure/app/clusterIp.yml
kubectl apply -f infrastructure/app/nodeport.yml
kubectl apply -f infrastructure/app/hpa.yml
kubectl apply -f infrastructure/app/deployment.yml

# Install Ingress Controller
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml
# Host ports are mapped only on the ingress-ready control-plane node.
kubectl -n ingress-nginx patch deployment ingress-nginx-controller --type=merge \
  -p '{"spec":{"template":{"spec":{"nodeSelector":{"kubernetes.io/os":"linux","ingress-ready":"true"}}}}}'
kubectl -n ingress-nginx rollout status deployment/ingress-nginx-controller --timeout=300s
kubectl apply -f infrastructure/ingress/ingress.yml
