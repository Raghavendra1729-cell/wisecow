# Wisecow on Kubernetes

Wisecow is a tiny web server written in bash. Each time you open the page, a cow gives you a random quote.

I put it in a Docker image, deployed it on Kubernetes with HTTPS, and set up GitHub Actions to build and deploy it on every push. The app itself is from https://github.com/nyrahul/wisecow and I left `wisecow.sh` as it was.

## Run it with Docker

```
docker build -t wisecow .
docker run --rm -p 4499:4499 wisecow
```

Then open http://localhost:4499

## Run it on Kubernetes

I used minikube.

```
minikube start --addons=ingress
./scripts/create-tls-secret.sh
kubectl apply -f k8s/
```

If the last command gives a webhook error, the ingress is still starting. Wait a few seconds and run it again.

To open it over HTTPS, keep this running:

```
kubectl port-forward -n ingress-nginx svc/ingress-nginx-controller 8443:443
```

and in another terminal:

```
curl --cacert tls.crt --resolve wisecow.local:8443:127.0.0.1 https://wisecow.local:8443/
```

The certificate is self-signed, so a browser will show a warning.

## Pipeline

When I push to `main`, GitHub Actions builds the image and pushes it to GitHub Container Registry. If that works, it deploys the new image and checks that the page opens over HTTPS.

I don't have a cloud cluster, so the deploy runs on a minikube cluster inside the GitHub runner. It is gone once the job finishes.

## Scripts

For the second problem I did the system health check and the application health check.

`system_health.sh` looks at CPU, memory, disk and the number of processes. If something goes over its limit, it prints an alert and saves it in `system_health.log`. It only works on Linux.

```
./scripts/system_health.sh
CPU_LIMIT=50 ./scripts/system_health.sh
```

`app_health.py` opens a URL and says UP or DOWN based on the status code. With `--interval` it keeps checking and shows the uptime.

```
python3 scripts/app_health.py http://localhost:4499
python3 scripts/app_health.py http://localhost:4499 --interval 10
```
