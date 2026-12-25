# AccuKnox DevOps Assessment

## PS1: Wisecow Application

Containerization and Kubernetes deployment of the
[Wisecow application](https://github.com/nyrahul/wisecow)
using Docker, GitHub Actions and TLS.

### Docker

```bash
docker build -t wisecow:local PS1
docker run -d --name wisecow -p 127.0.0.1:4499:4499 wisecow:local
```

Access the application at http://localhost:4499.

### CI/CD

GitHub Actions automates the following steps:

1. Build and test the Docker image.
2. Push the image to GitHub Container Registry (GHCR).
3. Create a Kubernetes cluster using Kind.
4. Deploy the application using Kubernetes manifests.
5. Verify the deployment and HTTPS connectivity.

The deployment runs automatically after a successful build on the main branch.

Kind provides a temporary Kubernetes environment for demonstrating automated deployment. The cluster is removed after the workflow completes.

[Successful CI/CD workflow run](https://github.com/Yashwanthtr17/accuknox-devops-assessment/actions/runs/51790945294)

### Kubernetes and TLS

The Kubernetes Deployment runs two replicas of Wisecow with an NGINX sidecar for HTTPS. The Kubernetes Service exposes port 443, and the TLS certificate is stored in a Kubernetes Secret.

A self-signed certificate is generated during the GitHub Actions deployment and used to verify HTTPS connectivity.

### Local Kubernetes Deployment (Optional)

```bash
minikube start --driver=docker
docker build -t wisecow:local PS1
minikube image load wisecow:local

kubectl create namespace wisecow
mkdir -p .tls

openssl req -x509 -nodes -newkey rsa:2048 -days 90 \
  -keyout .tls/tls.key -out .tls/tls.crt \
  -subj "/CN=wisecow.local" \
  -addext "subjectAltName=DNS:wisecow.local"

kubectl -n wisecow create secret tls wisecow-tls \
  --cert=.tls/tls.crt --key=.tls/tls.key

kubectl apply -f PS1/k8s/
kubectl -n wisecow rollout status deployment/wisecow
kubectl -n wisecow port-forward svc/wisecow 8443:443
```

Verify HTTPS from another terminal:

```bash
curl --cacert .tls/tls.crt \
  --resolve wisecow.local:8443:127.0.0.1 \
  https://wisecow.local:8443/
```

## PS2: Bash Scripts

### Objective 1: System Health Monitoring

Monitors CPU usage, memory usage, disk usage and process count.
Displays alerts when the predefined thresholds are exceeded.

```bash
bash PS2/system-health.sh
```

### Objective 4: Application Health Checker

Checks HTTP status codes and reports whether the application
is UP or DOWN.

```bash
bash PS2/app-health.sh http://localhost:4499/
```

## Source

Wisecow is adapted from nyrahul/wisecow under the Apache 2.0
License. See PS1/LICENSE.
