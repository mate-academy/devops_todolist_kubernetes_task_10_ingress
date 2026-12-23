#!/bin/bash
set -e

# 1. Cluster
if ! kind get clusters | grep -q '^todoapp$'; then
  kind create cluster --name todoapp --config ./cluster.yml
fi
kubectl config use-context kind-todoapp

# 2. Ingress controller (ingress-nginx, kind provider)
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.11.2/deploy/static/provider/kind/deploy.yaml
kubectl wait --namespace ingress-nginx \
  --for=condition=ready pod \
  --selector=app.kubernetes.io/component=controller \
  --timeout=180s

# 3. MySQL
kubectl apply -f ./infrastructure/mysql/ns.yml
kubectl apply -f ./infrastructure/mysql/secret.yml
kubectl apply -f ./infrastructure/mysql/configMap.yml
kubectl apply -f ./infrastructure/mysql/service.yml
kubectl apply -f ./infrastructure/mysql/statefulSet.yml
kubectl rollout status statefulset/mysql -n mysql --timeout=600s

# 4. Application
kubectl apply -f ./infrastructure/app/ns.yml
kubectl apply -f ./infrastructure/app/secret.yml
kubectl apply -f ./infrastructure/app/configMap.yml
kubectl apply -f ./infrastructure/app/pv.yml
kubectl apply -f ./infrastructure/app/pvc.yml
kubectl apply -f ./infrastructure/app/deployment.yml
kubectl apply -f ./infrastructure/app/clusterIp.yml
kubectl rollout status deployment/todoapp -n todoapp --timeout=300s

# 5. Ingress
kubectl apply -f ./infrastructure/ingress/ingress.yml
