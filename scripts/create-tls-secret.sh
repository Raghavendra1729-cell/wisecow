#!/usr/bin/env bash
# Makes a self-signed certificate for wisecow.local and saves it as a k8s secret.
set -e

openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
  -keyout tls.key -out tls.crt \
  -subj "/CN=wisecow.local" -addext "subjectAltName=DNS:wisecow.local"

kubectl create secret tls wisecow-tls --cert=tls.crt --key=tls.key \
  --dry-run=client -o yaml | kubectl apply -f -
