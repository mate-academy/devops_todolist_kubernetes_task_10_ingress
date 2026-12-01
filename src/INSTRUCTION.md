Apply the Ingress manifest:
```
kubectl apply -f infrastructure/ingress/ingress.yml
```

Verify the Ingress:
```
kubectl get ingress -n todoapp
kubectl describe ingress my-ingress -n todoapp
```

Open http://localhost in your browser and verify that the application is running.
Open the browser Developer Tools and check the Network tab. Make sure there are no requests with a 404 status code.