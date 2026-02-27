# Zero Downtime Kubernetes Deployments (Module 10 Project)

This repository implements the assignment using:
- Blue-Green deployment
- Rolling update deployment
- Canary deployment (Argo Rollouts)

The manifests currently use a public image (`hashicorp/http-echo`) so you can demonstrate quickly and capture screenshots.

## 1) What is in this repo

- `app.py`, `Dockerfile`, `requirements.txt` (your own app path for final submission)
- `blue-green-deployment.yaml`
- `rolling.yml`
- `argo-rollouts-canary.yaml`
- `QUICKSTART.md` (fast runbook)
- `COMMANDS.md` (command reference)

## 2) Prerequisites

- `kubectl`
- Kubernetes cluster (Minikube OR Docker Desktop Kubernetes OR kind)
- Optional: `argocd` / Argo Rollouts CLI plugin for canary

## 3) Choose your cluster access path

Use only one path below.

### Path A: Minikube

Use `minikube service ... --url` for app URLs.

### Path B: Docker Desktop Kubernetes / kind (recommended on Windows if no Minikube)

Use `kubectl port-forward` for app URLs.

Example:
```powershell
kubectl port-forward svc/web-app-service 8080:80
```
Then open: `http://localhost:8080`

## 4) Part 1 — Build and push your own image (for final submission)

You can demo first with public image, then switch to your own image tags (`v1`, `v2`, `latest`).

```powershell
docker login
docker build -t <DOCKER_USER>/zero-downtime-app:v1 .
docker push <DOCKER_USER>/zero-downtime-app:v1

docker build -t <DOCKER_USER>/zero-downtime-app:v2 .
docker push <DOCKER_USER>/zero-downtime-app:v2

docker tag <DOCKER_USER>/zero-downtime-app:v2 <DOCKER_USER>/zero-downtime-app:latest
docker push <DOCKER_USER>/zero-downtime-app:latest
```

## 5) Part 2 — Blue-Green deployment

### Deploy
```powershell
kubectl apply -f blue-green-deployment.yaml
kubectl get deploy,pods,svc -l app=web-app
```

### Access app

- Minikube:
```bash
minikube service web-app-service --url
curl $(minikube service web-app-service --url)
```

- Docker Desktop/kind:
```powershell
kubectl port-forward svc/web-app-service 8080:80
```
In another terminal:
```powershell
curl http://localhost:8080
```

### Switch blue → green (zero downtime)
```cmd
kubectl patch service web-app-service --type merge -p "{\"spec\":{\"selector\":{\"app\":\"web-app\",\"version\":\"green\"}}}"
```

PowerShell alternative:
```powershell
kubectl patch service web-app-service --type merge -p '{"spec":{"selector":{"app":"web-app","version":"green"}}}'
```

Rollback:
```cmd
kubectl patch service web-app-service --type merge -p "{\"spec\":{\"selector\":{\"app\":\"web-app\",\"version\":\"blue\"}}}"
```

## 6) Part 3 — Rolling update deployment

### Deploy
```powershell
kubectl apply -f rolling.yml
kubectl get deploy,pods,svc -l app=web-app-rolling
```

### Access app

- Minikube:
```bash
curl $(minikube service web-app-rolling-service --url)
```

- Docker Desktop/kind:
```powershell
kubectl port-forward svc/web-app-rolling-service 8081:80
```
In another terminal:
```powershell
curl http://localhost:8081
```

### Trigger update and observe
```powershell
kubectl rollout status deployment/web-app-rolling -w
kubectl get pods -l app=web-app-rolling -w
```

If using your own image flow:
```powershell
kubectl set image deployment/web-app-rolling web-app=<DOCKER_USER>/zero-downtime-app:latest
```

## 7) Part 4 — Canary deployment (Argo Rollouts)

### Install Argo Rollouts
```powershell
kubectl create namespace argo-rollouts
kubectl apply -n argo-rollouts -f https://github.com/argoproj/argo-rollouts/releases/latest/download/install.yaml
```

### Deploy rollout
```powershell
kubectl apply -f argo-rollouts-canary.yaml
kubectl get rollout,pods,svc
```

### Access app

- Minikube:
```bash
curl $(minikube service web-app-canary-service --url)
```

- Docker Desktop/kind:
```powershell
kubectl port-forward svc/web-app-canary-service 8082:80
```
In another terminal:
```powershell
curl http://localhost:8082
```

### Observe canary steps
```powershell
kubectl argo rollouts get rollout web-app-canary --watch
```

## 8) Zero downtime proof script

For Blue-Green (port-forward path):
```powershell
while ($true) {
  try {
    $r = Invoke-WebRequest -Uri http://localhost:8080 -UseBasicParsing -TimeoutSec 2
    Write-Host "$(Get-Date -Format 'HH:mm:ss') OK $($r.StatusCode) $($r.Content)" -ForegroundColor Green
  } catch {
    Write-Host "$(Get-Date -Format 'HH:mm:ss') FAIL" -ForegroundColor Red
  }
  Start-Sleep -Milliseconds 700
}
```

Then run switch command in a second terminal:
```cmd
kubectl patch service web-app-service --type merge -p "{\"spec\":{\"selector\":{\"app\":\"web-app\",\"version\":\"green\"}}}"
```

Expected: response text changes, no failed requests.

## 9) Screenshot checklist (for submission)

Capture these:

1. `kubectl get pods -o wide` for blue/green running
2. Browser/curl output before switch (blue)
3. Browser/curl output after switch (green)
4. Rolling update in progress (`kubectl get pods -w`)
5. Rolling update success (`kubectl rollout status ...`)
6. Canary rollout watch (`kubectl argo rollouts get rollout ... --watch`)
7. Zero-downtime continuous output during switch/update
8. Docker Hub tags page (`v1`, `v2`, `latest`) for final submission

## 10) Deliverables mapping

- Source code + Dockerfile + manifests: already in repo
- Docker Hub link: add your repository URL after pushing
- Proof screenshots/video: use checklist above
- Short report: use Sections 5–8 as your implementation summary

## 11) Cleanup

```powershell
kubectl delete -f blue-green-deployment.yaml
kubectl delete -f rolling.yml
kubectl delete -f argo-rollouts-canary.yaml
kubectl delete namespace argo-rollouts
```
