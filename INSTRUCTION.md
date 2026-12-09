# Deployment Instructions

## Prerequisites

- [kind](https://kind.sigs.k8s.io/) installed
- [kubectl](https://kubernetes.io/docs/tasks/tools/) installed
- Docker running

## Deploy to Kubernetes

Run the bootstrap script:
```bash
bash bootstrap.sh
```

Or manually step by step:
```bash
kind create cluster --config cluster.yml

# MySQL namespace and resources
kubectl apply -f .infrastructure/mysql/ns.yml
kubectl apply -f .infrastructure/mysql/configMap.yml
kubectl apply -f .infrastructure/mysql/secret.yml
kubectl apply -f .infrastructure/mysql/service.yml
kubectl apply -f .infrastructure/mysql/statefulSet.yml

# Todoapp namespace and resources
kubectl apply -f .infrastructure/app/ns.yml
kubectl apply -f .infrastructure/app/pv.yml
kubectl apply -f .infrastructure/app/pvc.yml
kubectl apply -f .infrastructure/app/secret.yml
kubectl apply -f .infrastructure/app/configMap.yml
kubectl apply -f .infrastructure/app/clusterIp.yml
kubectl apply -f .infrastructure/app/nodeport.yml
kubectl apply -f .infrastructure/app/hpa.yml
kubectl apply -f .infrastructure/app/deployment.yml

# Install Ingress Controller
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml

# Wait for Ingress Controller to be ready
kubectl wait --namespace ingress-nginx \
  --for=condition=ready pod \
  --selector=app.kubernetes.io/component=controller \
  --timeout=90s

# Apply Ingress
kubectl apply -f .infrastructure/ingress/ingress.yml
```

## Validate App is Running

Check all pods are running:
```bash
kubectl get pods -n todoapp
kubectl get pods -n mysql
```

Expected: all pods in `Running` status. MySQL StatefulSet should show 3 pods: `mysql-0`, `mysql-1`, `mysql-2`.

## Validate Ingress

Check Ingress is created:
```bash
kubectl get ingress -n todoapp
```

Expected output:
```
NAME           CLASS   HOSTS   ADDRESS     PORTS   AGE
mate-ingress   nginx   *       localhost   80      <age>
```

Check Ingress Controller is running on control-plane node:
```bash
kubectl get pods -n ingress-nginx -o wide
```

Expected: pod running on `kind-control-plane` node.

## Validate App is Accessible

Open in browser: http://localhost

Expected: ToDo app is running, no 404 errors in browser console.

Or via curl:
```bash
curl -I http://localhost
```

Expected: `HTTP/1.1 200 OK`
