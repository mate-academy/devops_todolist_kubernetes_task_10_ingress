# Validate the ToDo ingress

Prerequisites: Docker running, `kind`, `kubectl`, and `curl` installed, and host
ports 80, 443, 30007, and 30008 available. Run the commands from the repository root.

## Deploy

```sh
kind create cluster --name todoapp-ingress --config cluster.yml
kubectl config use-context kind-todoapp-ingress
bash bootstrap.sh
kubectl -n mysql rollout status statefulset/mysql --timeout=300s
kubectl -n todoapp rollout status deployment/todoapp --timeout=300s
kubectl -n todoapp get ingress todoapp-ingress
```

Bootstrap installs ingress-nginx, waits for its controller to become ready,
then applies `infrastructure/ingress/ingress.yml`. Application, MySQL, and ingress
manifests all live under `infrastructure/`. The ingress is in the `todoapp` namespace
so it can route to `todoapp-service` on service port 80 (container port 8080).
The controller is pinned to the `ingress-ready=true` node, where `cluster.yml`
maps host ports 80 and 443.

## Verify routing and assets

```sh
kubectl -n todoapp describe ingress todoapp-ingress
curl --fail --show-error http://localhost/
curl --fail --show-error http://localhost/auth/login/
curl --fail --show-error http://localhost/static/css/custom.css
curl --fail --show-error http://localhost/static/js/site.js
curl --fail --show-error http://localhost/static/images/favicon.png --output /dev/null
```

Expect HTTP 200 for each URL. There is one HTTP rule and one path rule, `/(.*)`,
with `pathType: ImplementationSpecific` and ingress class `nginx`. The regex
captures everything after the first slash; rewriting to `/$1` preserves the full
path, including `/static/...` and `/auth/login/`. No host restriction is set, so
requests for `localhost` match.

Open <http://localhost> in a browser. In Developer Tools, open Network, disable
the cache, and reload. Check that the page, CSS, JavaScript, and favicon load
without HTTP 404 responses. Follow Login and Register and check their assets as
well. The browser Console should contain no failed requests with status 404.

If the app returns 502/503, inspect its readiness and logs:

```sh
kubectl -n todoapp get pods
kubectl -n todoapp get endpointslices -l kubernetes.io/service-name=todoapp-service
kubectl -n todoapp logs deployment/todoapp
kubectl -n ingress-nginx logs deployment/ingress-nginx-controller
```

To remove only the cluster created above:

```sh
kind delete cluster --name todoapp-ingress
```
