# AccuKnox DevOps Assessment

## PS1: Wisecow on Kubernetes

The original [Wisecow application](https://github.com/nyrahul/wisecow) is containerized using Docker and deployed on Kubernetes. NGINX provides HTTPS using a Kubernetes TLS Secret. GitHub Actions builds and pushes the image to GHCR and deploys it on the main branch when CD is configured.

### Docker

```bash
docker build -t wisecow:local PS1
docker run --rm -p 127.0.0.1:4499:4499 wisecow:local
```

Open http://localhost:4499 in another terminal or browser.

### Kubernetes and TLS (Minikube)

Run these commands from the repository root:

```bash
minikube start --driver=docker
docker build -t wisecow:local PS1
minikube image load wisecow:local

kubectl create namespace wisecow
mkdir -p .tls
openssl req -x509 -nodes -newkey rsa:2048 -days 90 \
  -keyout .tls/tls.key -out .tls/tls.crt \
  -subj "/CN=wisecow.local" -addext "subjectAltName=DNS:wisecow.local"
kubectl -n wisecow create secret tls wisecow-tls \
  --cert=.tls/tls.crt --key=.tls/tls.key

kubectl apply -f PS1/k8s/
kubectl -n wisecow rollout status deployment/wisecow
kubectl -n wisecow get pods,svc
kubectl -n wisecow port-forward svc/wisecow 8443:443
```

From another terminal, verify HTTPS using the certificate:

```bash
curl --cacert .tls/tls.crt --resolve wisecow.local:8443:127.0.0.1 \
  https://wisecow.local:8443/
```

The Service exposes HTTPS only. NGINX forwards requests to Wisecow inside the same pod. The certificate is self-signed for local testing; use a trusted CA certificate for a public endpoint.

### GitHub Actions

- Push the repository to GitHub. The workflow builds, smoke-tests and pushes the image with the commit SHA as its tag using `GITHUB_TOKEN`.
- After the first successful push, make the GHCR package public so Kubernetes can pull it.
- To enable CD: create the namespace and TLS Secret in the target cluster, add a Base64-encoded, limited-access kubeconfig as the repository secret `KUBECONFIG_BASE64`, and set the repository variable `ENABLE_DEPLOYMENT=true`. Set `KUBECTL_VERSION` if needed to match your cluster.
- Push to main. The workflow updates the Deployment and checks its rollout.

The runner must be able to reach the Kubernetes API; GitHub-hosted runners cannot access a local-only Minikube cluster. Do not commit kubeconfig, passwords or TLS private keys.

## PS2: Bash scripts

**Objective 1: System health monitoring**

```bash
bash PS2/system-health.sh
```

Checks CPU, memory, local disk usage and process count. Prints alerts when the configured thresholds are exceeded. Thresholds can be changed at the top of the script.

**Objective 4: Application health checker**

```bash
bash PS2/app-health.sh http://localhost:4499/
```

Reports UP for HTTP 2xx and DOWN for other status codes, timeouts or connection failures. For HTTPS with a local certificate, set `CURL_CA_BUNDLE=.tls/tls.crt`.

Wisecow source is adapted from nyrahul/wisecow, under Apache License 2.0 (see PS1/LICENSE).

