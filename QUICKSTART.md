# QUICKSTART (Screenshot-Friendly)

This runbook is optimized for fast assignment demo and evidence capture.

## A. Pre-check

```powershell
kubectl cluster-info
kubectl get nodes
```

If these fail, start your cluster first.

---

## B. Deploy all strategies

```powershell
kubectl apply -f blue-green-deployment.yaml
kubectl apply -f rolling.yml
kubectl apply -f argo-rollouts-canary.yaml
```

Verify:

```powershell
kubectl get deploy,pods,svc
```

---

## C. Access method (choose one)

### Option 1: Minikube

```bash
BG_URL=$(minikube service web-app-service --url)
ROLL_URL=$(minikube service web-app-rolling-service --url)
CANARY_URL=$(minikube service web-app-canary-service --url)

curl $BG_URL
curl $ROLL_URL
curl $CANARY_URL
```

### Option 2: Docker Desktop / kind / Windows without Minikube

Open 3 terminals:

Terminal 1:

```cmd
kubectl port-forward svc/web-app-service 8080:80
```

Terminal 2:

```cmd
kubectl port-forward svc/web-app-rolling-service 8081:80
```

Terminal 3:

```cmd
kubectl port-forward svc/web-app-canary-service 8082:80
```

Terminal 4 (tests):

```cmd
curl http://localhost:8080
curl http://localhost:8081
curl http://localhost:8082
```

---

## D. Blue-Green zero-downtime demo

Terminal A (continuous requests):

```cmd
:loop
curl http://localhost:8080
timeout /t 1 >nul
goto loop
```

Terminal B (switch):

```cmd
kubectl patch service web-app-service --type merge -p "{\"spec\":{\"selector\":{\"app\":\"web-app\",\"version\":\"green\"}}}"
```

Verify selector and endpoints moved to green:

```cmd
kubectl get svc web-app-service -o jsonpath="{.spec.selector}"
echo.
kubectl get endpoints web-app-service
kubectl get pods -l app=web-app,version=green
```

Important for Docker Desktop/kind + port-forward:

- `kubectl port-forward svc/...` can stay attached to the previously selected pod.
- After switching blue→green, stop port-forward (`Ctrl+C`) and start it again:

```cmd
kubectl port-forward svc/web-app-service 8080:80
curl http://localhost:8080
```

Now response should be `Version v2 - Green Environment (NEW VERSION)`.

Rollback:

```cmd
kubectl patch service web-app-service --type merge -p "{\"spec\":{\"selector\":{\"app\":\"web-app\",\"version\":\"blue\"}}}"
```

### CMD quick test flow (copy-paste)

Terminal 1:

```cmd
kubectl apply -f blue-green-deployment.yaml
kubectl port-forward svc/web-app-service 8080:80
```

Terminal 2:

```cmd
curl http://localhost:8080
kubectl patch service web-app-service --type merge -p "{\"spec\":{\"selector\":{\"app\":\"web-app\",\"version\":\"green\"}}}"
```

Back to Terminal 1: stop port-forward with `Ctrl+C` and run again:

```cmd
kubectl port-forward svc/web-app-service 8080:80
```

Terminal 2:

```cmd
curl http://localhost:8080
```

Expected output after switch: `Version v2 - Green Environment (NEW VERSION)`.

---

## E. Rolling update demo

Observe:

```powershell
kubectl rollout status deployment/web-app-rolling -w
kubectl get pods -l app=web-app-rolling -w
```

Trigger update (if using your own image):

```cmd
kubectl patch deployment web-app-rolling --type="json" -p="[{\"op\":\"replace\",\"path\":\"/spec/template/spec/containers/0/args\",\"value\":[\"-text=Rolling Update Deployment - Version 2.0\"]}]"
```

If using your own Docker image tags instead, trigger update with:

```cmd
kubectl set image deployment/web-app-rolling web-app=<DOCKER_USER>/zero-downtime-app:latest
```

---

## F. Canary demo

```powershell
kubectl argo rollouts get rollout web-app-canary --watch
```

If needed:

```powershell
kubectl argo rollouts promote web-app-canary
```

---

## G. Exact screenshots to capture

1. `kubectl get deploy,pods,svc`
2. `curl` output for blue before switch
3. `curl` output for green after switch
4. Rolling pods during update (`kubectl get pods -w`)
5. Rolling completion (`kubectl rollout status ...`)
6. Canary watch output (`kubectl argo rollouts ... --watch`)
7. Continuous test output showing no failures
8. Docker Hub tags page (`v1`, `v2`, `latest`) for final submission
