# How to run and check the app

You need Docker, `kind` and `kubectl`. Ports 80 and 443 on your computer must be free.
Run all commands from the project root. On Windows, use Git Bash.

## Run

1. Create the cluster:

   ```bash
   kind create cluster --config cluster.yml
   ```

2. Deploy the app, the database and the ingress controller:

   ```bash
   bash bootstrap.sh
   ```

3. Move the controller to the control-plane node:

   ```bash
   kubectl patch deployment ingress-nginx-controller -n ingress-nginx \
     -p '{"spec":{"template":{"spec":{"nodeSelector":{"ingress-ready":"true"}}}}}'
   kubectl rollout status deployment ingress-nginx-controller -n ingress-nginx
   ```

   Port 80 on your computer is only connected to this node. If the controller starts on
   a worker, `http://localhost` won't respond.

4. Apply the Ingress:

   ```bash
   kubectl apply -f .infrastructure/ingress/ingress.yml
   ```

   If you get a `failed calling webhook` error, wait half a minute and run it again.

## Check

1. See if everything has started:

   ```bash
   kubectl get pods -n todoapp
   kubectl get pods -n mysql
   kubectl get pods -n ingress-nginx -o wide
   kubectl get ingress -n todoapp
   ```

   The pods should be `Running` and ready (for example, `1/1`), and the controller should be
   on the node with `control-plane` in its name. The database can take a few minutes to start.

2. Open <http://localhost> in your browser. You should see the ToDo app.

3. Open <http://localhost/api/>. You should see the API page. This means the Ingress
   passes other paths to the app too, not just the home page.

4. Press F12, open the Network tab and reload the page. There should be no requests with a 404 status.

## If something doesn't work

- **The page doesn't open at all.** The controller is most likely not on the control-plane node. Repeat step 3 of "Run".
- **404 from nginx.** The controller works but doesn't know where to send the request. Check that you applied the Ingress (step 4).
- **503 from nginx.** The app isn't ready yet. Check the pods in `todoapp` and wait a little.

## Clean up

```bash
kind delete cluster
```

If you gave the cluster a name when you created it, add it: `kind delete cluster --name <name>`.
