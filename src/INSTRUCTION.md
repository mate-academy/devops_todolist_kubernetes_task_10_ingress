Create the cluster:
```
kind create cluster --config cluster.yml
```

Deploy the application and Ingress Controller:
```
bash bootstrap.sh
```

Apply the Ingress:
```
kubectl apply -f ./infrastructure/ingress/ingress.yml
```

Verify the Ingress:
```
kubectl get ingress -n todoapp
kubectl describe ingress my-ingress -n todoapp
```

Open http://localhost and verify that the application is running.
Check the browser Console and Network tab for 404 errors.