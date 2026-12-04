# Ingress Controller for the Django ToDo Application

## Overview

Expose the Django ToDo application at **http://localhost/** through ingress-nginx.
The application image is `ikulyk404/todoapp:4.0.1`.

| Namespace | Resources | Manifest directory |
| --- | --- | --- |
| `mysql` | MySQL StatefulSet with three Pods and persistent storage | `.infrastructure/mysql/` |
| `todoapp` | Django Deployment, Services, storage, HPA, and application Ingress | `.infrastructure/app/` and `.infrastructure/ingress/` |
| `ingress-nginx` | Ingress controller and admission webhook | Remote GitHub manifest |

## Deploy

Docker, `kind`, and `kubectl` must be available. Run from the repository root:

```bash
chmod +x bootstrap.sh
./bootstrap.sh
```

The current `bootstrap.sh`:

1. Creates the `kind` cluster from `cluster.yml` if it does not exist, selects context `kind-kind`, and waits for ready nodes.
2. Applies the MySQL and application manifests from `.infrastructure/mysql/` and `.infrastructure/app/`.
3. Installs ingress-nginx using:

   ```bash
   kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml
   ```

4. Patches the controller Deployment with `kubernetes.io/os: linux` and `ingress-ready: "true"` under `spec.template.spec.nodeSelector`.
5. Waits for the controller rollout, then applies `.infrastructure/ingress/ingress.yml`.

The patch places the controller on `kind-control-plane`, where `cluster.yml` sets the `ingress-ready=true` label and maps host ports `80` and `443`. This allows requests to `localhost:80` to reach the controller. The application is connected through the Ingress backend and Service.

An existing cluster is reused without reapplying `cluster.yml`; it must already have these port mappings and the node label. A failed command stops the script; check its output before continuing validation.

## Ingress Routing

`.infrastructure/ingress/ingress.yml` defines `todo-ingress` in namespace `todoapp`, using Ingress class `nginx`, one HTTP rule, and one path rule:

```yaml
nginx.ingress.kubernetes.io/use-regex: "true"
nginx.ingress.kubernetes.io/rewrite-target: /$1
```

The path `/(.*)` captures everything after the initial `/`. The controller forwards it as `/$1` to `todoapp-service:80`, which targets application port `8080`. For example, `/api/health` reaches the application as `/api/health`; `/` remains `/`.

## Validate Kubernetes Resources

```bash
# MySQL: expect 3/3 ready replicas and three Running, 1/1-ready Pods.
kubectl rollout status statefulset/mysql -n mysql --timeout=300s
kubectl get statefulset mysql -n mysql
kubectl get pods -n mysql -l app=mysql
kubectl get pvc -n mysql

# Application: expect a successful rollout and ready Pods.
kubectl rollout status deployment/todoapp -n todoapp --timeout=300s
kubectl get pods -n todoapp -l app=todoapp

# Controller: expect a successful rollout and a ready Pod on kind-control-plane.
kubectl rollout status deployment/ingress-nginx-controller -n ingress-nginx --timeout=180s
kubectl get pods -n ingress-nginx -l app.kubernetes.io/component=controller -o wide

# Routing: expect class nginx, backend todoapp-service:80, and ready Service endpoints.
kubectl get ingress todo-ingress -n todoapp
kubectl describe ingress todo-ingress -n todoapp
kubectl get service todoapp-service -n todoapp
kubectl get endpointslices -n todoapp -l kubernetes.io/service-name=todoapp-service
```

MySQL Pods are `mysql-0`, `mysql-1`, and `mysql-2`; their PVCs should be `Bound`. Three StatefulSet replicas do not configure MySQL data replication.

## Validate HTTP and Browser Access

```bash
curl -i http://localhost/
curl -i -L http://localhost/api
curl -i http://localhost/api/health
curl -i http://localhost/api/ready
```

Expect HTTP `200` for the main page and health/readiness endpoints once the application is ready. `/api` may redirect to `/api/`; `-L` follows the redirect to the API page. The readiness endpoint intentionally returns `500` during the first 30 seconds of application startup.

In a browser, open `http://localhost/`, `/api`, `/api/health`, and `/api/ready`. Sign in or register, create a list and a task, and refresh to check application behavior. With Developer Tools open, check **Network** and **Console** while navigating: pages, CSS, JavaScript, and images must load without `404` responses.

The assignment is ready for submission when the resources are ready, the application works through `http://localhost/`, and browser requests have no `404` errors. Create a pull request with the changes and attach its link on the learning platform.
