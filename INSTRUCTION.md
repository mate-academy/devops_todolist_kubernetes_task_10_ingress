# Ingress for the ToDo app

## Prerequisites
Docker, `kind` and `kubectl` installed. Ports 80 and 443 on the host must be free.

## Deploy
Run from the root of the repository (Linux, macOS, WSL or Git Bash):
```bash
bash bootstrap.sh
```
It creates the kind cluster `todoapp` from `./cluster.yml` (ports 80 and 443 are mapped to the host), installs the ingress-nginx controller, deploys MySQL and the application (namespace, Secret, ConfigMap, PersistentVolume, Deployment, ClusterIP Service) from `./infrastructure/mysql` and `./infrastructure/app`, and applies the Ingress from `./infrastructure/ingress/ingress.yml`.

## How to validate
1. Cluster is up:
   ```bash
   kubectl get nodes
   ```
2. Ingress controller is running:
   ```bash
   kubectl get pods -n ingress-nginx
   ```
   Expected: the controller pod is `1/1 Running`.
3. MySQL and the application are running:
   ```bash
   kubectl get pods -n mysql
   kubectl get pods,svc -n todoapp
   ```
   Expected: `mysql-0..2` and the `todoapp` pod are `1/1 Running`.
4. Ingress is created (manifest `./infrastructure/ingress/ingress.yml`):
   ```bash
   kubectl get ingress -n todoapp
   ```
   Expected: `todoapp-ingress` with class `nginx`.
5. Open http://localhost in a browser. The ToDo list landing page must be shown.
6. Open the browser developer tools (F12), tabs Console and Network, and reload the page. There must be no requests with the 404 status code.
7. Check from the command line (the landing page and the API are documented in the README):
   ```bash
   curl -i http://localhost/
   curl -i http://localhost/api/
   ```
   Expected: status `200` for both.

## Cleanup
```bash
kind delete cluster --name todoapp
```
