# Deployment Commands Reference

## Cluster health

```powershell
kubectl cluster-info
kubectl get nodes
kubectl get all
```

## Apply manifests

```powershell
kubectl apply -f blue-green-deployment.yaml
kubectl apply -f rolling.yml
kubectl apply -f argo-rollouts-canary.yaml
```

## Blue-Green

```cmd
kubectl get deploy,pods,svc -l app=web-app
kubectl patch service web-app-service --type merge -p "{\"spec\":{\"selector\":{\"app\":\"web-app\",\"version\":\"green\"}}}"
kubectl patch service web-app-service --type merge -p "{\"spec\":{\"selector\":{\"app\":\"web-app\",\"version\":\"blue\"}}}"
```

## Rolling

```powershell
kubectl get deploy,pods,svc -l app=web-app-rolling
kubectl rollout status deployment/web-app-rolling -w
kubectl rollout history deployment/web-app-rolling
kubectl rollout undo deployment/web-app-rolling
```

## Canary (Argo Rollouts)

```powershell
kubectl get rollout,pods,svc
kubectl argo rollouts get rollout web-app-canary --watch
kubectl argo rollouts promote web-app-canary
kubectl argo rollouts abort web-app-canary
```

## Access services (Minikube)

```bash
minikube service web-app-service --url
minikube service web-app-rolling-service --url
minikube service web-app-canary-service --url
```

## Access services (Docker Desktop / kind / Windows)

```cmd
kubectl port-forward svc/web-app-service 8080:80
kubectl port-forward svc/web-app-rolling-service 8081:80
kubectl port-forward svc/web-app-canary-service 8082:80
```

In another terminal:
```cmd
curl http://localhost:8080
curl http://localhost:8081
curl http://localhost:8082
```

## Zero-downtime continuous check

```cmd
:loop
curl http://localhost:8080
timeout /t 1 >nul
goto loop
```

## Blue-Green switch (CMD-safe)

```cmd
kubectl patch service web-app-service --type merge -p "{\"spec\":{\"selector\":{\"app\":\"web-app\",\"version\":\"green\"}}}"
kubectl get svc web-app-service -o jsonpath="{.spec.selector}"
echo.
kubectl get endpoints web-app-service
```

If output still looks blue on `curl`, restart port-forward and test again:

```cmd
kubectl port-forward svc/web-app-service 8080:80
curl http://localhost:8080
```

## Cleanup

```powershell
kubectl delete -f blue-green-deployment.yaml
kubectl delete -f rolling.yml
kubectl delete -f argo-rollouts-canary.yaml
kubectl delete namespace argo-rollouts
```
