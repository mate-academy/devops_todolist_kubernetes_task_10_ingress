# Ingress Configuration – Validation Instructions

## 1. Objective

Validate that the Kubernetes Ingress resource correctly routes incoming HTTP traffic to the `todoapp` application.

The Ingress configuration should:

- Define exactly one HTTP rule.
- Define one path-based routing rule.
- Match requests using the `/` path and a regular expression.
- Capture the requested path using regex capture groups.
- Rewrite the incoming request path using the NGINX Ingress Controller rewrite annotation.
- Forward traffic to the `todoapp` Service on port `80`.

## 2. Apply the Ingress Configuration

Apply the manifest:

```bash
kubectl apply -f .infrastructure/ingress.yml
```

Verify that the resource was created:

```bash
kubectl get ingress -A
```

Inspect the Ingress configuration:

```bash
kubectl describe ingress todo-ingress -n todoapp
```

## 3. Validate the Ingress Specification

Retrieve the Ingress YAML:

```bash
kubectl get ingress todo-ingress -n todoapp -o yaml
```

Verify the following:

- The resource uses `networking.k8s.io/v1`.
- There is exactly one HTTP rule.
- There is exactly one path-based routing rule.
- The path uses the configured regular expression.
- `pathType` is `ImplementationSpecific`.
- The backend Service is `todoapp`.
- The backend Service port is `80`.
- The annotations include:
  - `nginx.ingress.kubernetes.io/rewrite-target: /$2`

## 4. Verify the Backend Service

Confirm that the application Service exists:

```bash
kubectl get svc todoapp -n todoapp
```

Inspect its configuration:

```bash
kubectl describe svc todoapp -n todoapp
```

Verify that the Service exposes port `80` and has active endpoints:

```bash
kubectl get endpoints todoapp -n todoapp
```

Alternatively, on newer Kubernetes versions:

```bash
kubectl get endpointslices -n todoapp
```

The Service should have endpoints corresponding to the running application Pods.

## 5. Verify the Ingress Controller

Check that the NGINX Ingress Controller is running:

```bash
kubectl get pods -A | grep ingress
```

Check the Ingress address:

```bash
kubectl get ingress todo-ingress -n todoapp
```

If the controller exposes an external IP or hostname, use it for HTTP testing.

## 6. Test HTTP Routing

Send an HTTP request to the Ingress endpoint:

```bash
curl -i http://<INGRESS_ADDRESS>/
```

Test a nested application path:

```bash
curl -i http://<INGRESS_ADDRESS>/todos/123
```

Expected behavior:

- Requests should reach the `todoapp` Service.
- The NGINX rewrite rule should forward the captured path to the backend.
- The application should return its expected HTTP response.

Note: The exact HTTP status code depends on the application's routes and implementation. A `404` from the application does not necessarily mean Ingress routing failed.

## 7. Troubleshooting

If requests fail, investigate the following:

**Ingress resource:**

```bash
kubectl describe ingress todo-ingress -n todoapp
```

**Application Pods:**

```bash
kubectl get pods -n todoapp
```

**Service endpoints:**

```bash
kubectl get endpoints todoapp -n todoapp
```

**Ingress Controller logs:**

```bash
kubectl logs -n ingress-nginx deployment/ingress-nginx-controller
```