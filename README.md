# Wisecow on Kubernetes

Wisecow is a small web server written in bash. Every time you open it, a cow tells you a random quote.
In this project I put it in a Docker image, deployed it on Kubernetes with HTTPS, and added a GitHub Actions pipeline.

The app (`wisecow.sh`) is from https://github.com/nyrahul/wisecow. I did not change it.

## Files

- `Dockerfile` - builds the image
- `k8s/` - deployment, service and ingress
- `scripts/create-tls-secret.sh` - makes a self-signed certificate and saves it as a Kubernetes secret
- `.github/workflows/ci-cd.yaml` - the pipeline
- `scripts/system_health.sh` and `scripts/app_health.py` - problem statement 2

## Run with Docker

```
docker build -t wisecow .
docker run --rm -p 4499:4499 wisecow
```

Open http://localhost:4499

## Run on Kubernetes (minikube)

```
minikube start --addons=ingress
./scripts/create-tls-secret.sh
kubectl apply -f k8s/
kubectl get pods
```

If the ingress gives a webhook error, it is still starting. Wait a few seconds and run `kubectl apply -f k8s/` again.

To open it over HTTPS on Mac, keep this running in one terminal:

```
kubectl port-forward -n ingress-nginx svc/ingress-nginx-controller 8443:443
```

and in another terminal:

```
curl --cacert tls.crt --resolve wisecow.local:8443:127.0.0.1 https://wisecow.local:8443/
```

The browser shows a warning because the certificate is self-signed. A real domain would need a certificate from something like Let's Encrypt.

## CI/CD

On every push to `main`:

1. `build` builds the image and pushes it to GitHub Container Registry, tagged with `latest` and the commit id.
2. `deploy` runs only if the build passed. It deploys the new image to Kubernetes and checks the app over HTTPS.

I don't have a cloud cluster, so the deploy job starts a minikube cluster on the GitHub runner. That cluster is deleted when the job ends. For a permanent cluster, the minikube step would be replaced with that cluster's login.

## Problem statement 2

I picked the system health script and the application health checker.

System health (Linux only). It checks CPU, memory, disk and number of processes. Alerts are printed and also saved in `system_health.log`.

```
./scripts/system_health.sh
CPU_LIMIT=50 ./scripts/system_health.sh
```

Application health. 2xx and 3xx status codes mean UP, anything else or no response means DOWN.

```
python3 scripts/app_health.py http://localhost:4499
python3 scripts/app_health.py https://wisecow.local:8443 --insecure --interval 10
```

With `--interval` it keeps checking and shows the uptime percentage. The second command needs `127.0.0.1 wisecow.local` in `/etc/hosts`.
