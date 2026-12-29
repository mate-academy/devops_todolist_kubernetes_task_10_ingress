# Ingress for the ToDo app

## 1. Create a cluster

Create a kind cluster with one control-plane and two worker nodes:

```bash
kind create cluster --config cluster.yml
```

## 2. Deploy the application

The script deploys the app, the MySQL database and the Ingress Controller:

```bash
bash bootstrap.sh
```

## 3. Move the Ingress Controller to the control-plane node

Port 80 is only open on the control-plane node, so the Ingress Controller must run there:

```bash
kubectl patch deployment ingress-nginx-controller -n ingress-nginx -p '{"spec":{"template":{"spec":{"nodeSelector":{"ingress-ready":"true"}}}}}'
```

## 4. Wait until all pods are ready

All pods should have the `Running` status:
(admission pods may be `Completed`)

```bash
kubectl get pods -A
```

## 5. Apply the Ingress

The Ingress routes all requests from `http://localhost` to `todoapp-service`:

```bash
kubectl apply -f .infrastructure/ingress/ingress.yml
```

## 6. Validate the result

Open `http://localhost` in the browser. The ToDo app should be displayed, and there should be no 404 errors in the browser console.