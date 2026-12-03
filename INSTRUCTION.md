Create Kubernetes cluster

command:
kind create cluster --config cluster.yml


Deploy the application and Ingress Controller

command:
chmod +x bootstrap.sh
./bootstrap.sh


Apply Ingress configuration

command:
kubectl apply -f ./infrastructure/ingress/ingress.yml


Validate the application

Open http://localhost in your browser.

Verify that:
- The application is accessible.
- The application loads successfully.
- There are no requests returning HTTP 404 in the browser console.

Verify Kubernetes resources

comands:
kubectl get pods -n mysql
kubectl get pods -n todoapp
kubectl get pods -n ingress-nginx
kubectl get ingress -n todoapp
