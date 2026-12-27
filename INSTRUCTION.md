# ToDo App with Ingress

## Prerequisites
- Kind installed
- `kubectl` configured
- Port 80 available on the host machine

## Deploy

Create the Kind cluster:

```bash
kind create cluster --config cluster.yml --name todoapp-cluster
```

Then run the bootstrap script:

```bash
chmod +x bootstrap.sh
./bootstrap.sh
```

## Validate Ingress Controller

```bash
kubectl get pods -n ingress-nginx
kubectl get svc -n ingress-nginx
```

Expected: the controller pod is `Running`, and the service exposes port 80.

## Validate Ingress Resource

```bash
kubectl get ingress -n mateapp
kubectl describe ingress -n mateapp todoapp-ingress
```

Expected: the Ingress has one rule with path `/(.*)` and a rewrite to `/$1`, pointing to `todoapp-clusterip:8000`.

## Validate Application Access

Open your browser at:

[http://localhost](http://localhost)

You should see the ToDo application landing page.

Alternatively, use curl:

```bash
curl -i http://localhost
```

Expected: HTTP `200 OK` with the ToDo app HTML.

## Validate No 404 Errors in Browser Console

Open the browser developer tools (F12) → Network tab, reload `http://localhost`, and confirm that no requests return `404 Not Found`.

## Troubleshooting

If `http://localhost` returns 404:
- Check that the Ingress backend service name matches the actual Service in namespace `mateapp`.
- Check that the Service selector matches the Pod labels (`app: todolist`).
- Check the ingress-nginx controller logs:

```bash
kubectl logs -n ingress-nginx -l app.kubernetes.io/component=controller
```
