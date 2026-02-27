# WSL/Linux Quick Reference Guide

## 🔴 Problem: Cannot access localhost:30090

When using **WSL** or **Linux**, you cannot access Kubernetes NodePort services via `localhost`. You must use the **Minikube IP** instead.

## ✅ Solution: Use Minikube Service URL

### Quick Commands:

```bash
# Get the service URL (recommended)
minikube service web-app-service --url

# This outputs something like: http://192.168.49.2:30090
# Use this URL for all your tests!

# Test immediately
curl $(minikube service web-app-service --url)
```

---

## 🚀 Step-by-Step Guide

### 1. Check Your Cluster

```bash
# Verify minikube is running
minikube status

# Check deployments and services
kubectl get all

# Verify pods are running
kubectl get pods -l app=web-app
```

### 2. Get Service URLs

```bash
# Blue-Green service
minikube service web-app-service --url
# Example output: http://192.168.49.2:30090

# Rolling service
minikube service web-app-rolling-service --url
# Example output: http://192.168.49.2:30081

# Canary service
minikube service web-app-canary-service --url
# Example output: http://192.168.49.2:30082
```

### 3. Test the Services

```bash
# Save URLs as variables for easy use
BG_URL=$(minikube service web-app-service --url)
ROLLING_URL=$(minikube service web-app-rolling-service --url)
CANARY_URL=$(minikube service web-app-canary-service --url)

# Test Blue-Green
curl $BG_URL

# Test Rolling
curl $ROLLING_URL

# Test Canary
curl $CANARY_URL
```

---

## 🧪 Zero Downtime Testing

### Blue-Green Continuous Test

```bash
# Get service URL
SERVICE_URL=$(minikube service web-app-service --url)

# Run continuous test
while true; do
    RESPONSE=$(curl -s -w "\n%{http_code}" $SERVICE_URL)
    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    CONTENT=$(echo "$RESPONSE" | head -n-1)

    if [ "$HTTP_CODE" = "200" ]; then
        echo "$(date '+%H:%M:%S') ✓ $CONTENT"
    else
        echo "$(date '+%H:%M:%S') ✗ FAILED (HTTP $HTTP_CODE)"
    fi
    sleep 1
done
```

**In another terminal**, switch to green:

```bash
kubectl patch service web-app-service -p '{"spec":{"selector":{"version":"green"}}}'
```

You should see the output change from "Blue Environment" to "Green Environment" **without any errors**!

### Rolling Update Continuous Test

```bash
# Get service URL
ROLLING_URL=$(minikube service web-app-rolling-service --url)

# Run continuous test
while true; do
    if curl -s $ROLLING_URL > /dev/null; then
        echo "$(date '+%H:%M:%S') ✓ OK"
    else
        echo "$(date '+%H:%M:%S') ✗ FAILED"
    fi
    sleep 0.5
done
```

**In another terminal**, trigger update:

```bash
kubectl set env deployment/web-app-rolling APP_VERSION="v2.0-updated"
```

Watch pods being replaced with zero downtime!

---

## 🌐 Access from Windows Browser

If you want to access the service from your Windows browser:

### Method 1: Use Minikube IP (Recommended)

```bash
# Get minikube IP
minikube ip
# Example output: 192.168.49.2

# In Windows browser, go to:
# http://192.168.49.2:30090  (Blue-Green)
# http://192.168.49.2:30081  (Rolling)
# http://192.168.49.2:30082  (Canary)
```

### Method 2: Port Forwarding

```bash
# Port forward to localhost
kubectl port-forward svc/web-app-service 8080:80

# Now access from Windows browser:
# http://localhost:8080
```

**Note**: Port forwarding must remain running in the terminal.

---

## 📊 Useful Commands

```bash
# Get minikube IP
minikube ip

# Get all service URLs at once
minikube service list

# Open service in default browser (if available)
minikube service web-app-service

# Check service details
kubectl describe svc web-app-service

# Check which pods are behind the service
kubectl get endpoints web-app-service

# View service in detail
kubectl get svc web-app-service -o yaml
```

---

## 🔧 Alternative: Change Service Type

If you prefer using `localhost`, change the service type to `ClusterIP` and use port forwarding:

```bash
# Change service type
kubectl patch svc web-app-service -p '{"spec":{"type":"ClusterIP"}}'

# Port forward
kubectl port-forward svc/web-app-service 8080:80

# Access via localhost
curl http://localhost:8080
```

---

## ✅ Summary

**Always remember in WSL/Linux:**

❌ Don't use: `http://localhost:30090`  
✅ Use instead: `$(minikube service web-app-service --url)`

**Quick test pattern:**

```bash
# Save URL
URL=$(minikube service <service-name> --url)

# Use URL
curl $URL
```

**For continuous testing:**

```bash
URL=$(minikube service <service-name> --url)
while true; do curl -s $URL && echo " ✓" || echo " ✗"; sleep 1; done
```

---

## 🎯 Your Current Issue - Fixed!

```bash
# Instead of this (doesn't work in WSL):
curl http://localhost:30090

# Use this:
curl $(minikube service web-app-service --url)

# Or save it first:
SERVICE_URL=$(minikube service web-app-service --url)
echo "Service URL: $SERVICE_URL"
curl $SERVICE_URL
```

Now your services should be accessible! 🚀

---

## 🐳 Special Note: Minikube with Docker Driver on Linux

If you're using **minikube with Docker driver on Linux/WSL**, the `minikube service` command creates a **tunnel** that requires the terminal to stay open.

### Method 1: Use the Tunnel (Recommended)

```bash
# Start the tunnel (this command will keep running)
minikube service web-app-service

# This will:
# 1. Create a tunnel at http://127.0.0.1:<random-port>
# 2. Open it in your default browser (if available)
# 3. Keep the tunnel open while the terminal is active
```

**In another terminal**, test the service:

```bash
# The tunnel URL will be shown, e.g., http://127.0.0.1:45663
curl http://127.0.0.1:45663
```

### Method 2: Port Forwarding (Easier for Testing)

This is the **recommended method** for Docker driver:

```bash
# Port forward the service to localhost
kubectl port-forward svc/web-app-service 8080:80

# This keeps running - leave it open
```

**In another terminal**:

```bash
# Now you can use localhost!
curl http://localhost:8080

# Test continuously
while true; do curl -s http://localhost:8080 && echo " ✓" || echo " ✗"; sleep 1; done
```

### Method 3: Access via kubectl proxy

```bash
# Start kubectl proxy
kubectl proxy --port=8001

# In another terminal
curl http://localhost:8001/api/v1/namespaces/default/services/web-app-service:80/proxy/
```

### 🎯 Recommended Setup for Docker Driver

**Terminal 1** - Port forward Blue-Green service:

```bash
kubectl port-forward svc/web-app-service 8080:80
```

**Terminal 2** - Port forward Rolling service:

```bash
kubectl port-forward svc/web-app-rolling-service 8081:80
```

**Terminal 3** - Port forward Canary service:

```bash
kubectl port-forward svc/web-app-canary-service 8082:80
```

**Terminal 4** - Run tests:

```bash
# Test Blue-Green
curl http://localhost:8080

# Test Rolling
curl http://localhost:8081

# Test Canary
curl http://localhost:8082

# Continuous test
while true; do
    echo -n "$(date '+%H:%M:%S') - "
    curl -s http://localhost:8080 && echo " ✓" || echo " ✗"
    sleep 1
done
```

### 🔄 Blue-Green Deployment with Port Forwarding

**Terminal 1** - Keep port forwarding running:

```bash
kubectl port-forward svc/web-app-service 8080:80
```

**Terminal 2** - Continuous test:

```bash
while true; do
    echo "$(date '+%H:%M:%S') - $(curl -s http://localhost:8080)"
    sleep 1
done
```

**Terminal 3** - Switch to green:

```bash
# Watch the output in Terminal 2 change from "Blue" to "Green"
kubectl patch service web-app-service -p '{"spec":{"selector":{"version":"green"}}}'

# Switch back to blue
kubectl patch service web-app-service -p '{"spec":{"selector":{"version":"blue"}}}'
```

You should see **zero errors** in Terminal 2 during the switch! 🎉
