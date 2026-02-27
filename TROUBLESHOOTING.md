# Troubleshooting Guide - Kubernetes Cluster Connection Issues

## 🔴 Error: "connection refused" when running kubectl

This error means kubectl cannot connect to your Kubernetes cluster.

## ✅ Solution Steps

### Step 1: Check if Kubernetes Cluster is Running

#### For Minikube:

```bash
# Check minikube status
minikube status

# If not running, start it
minikube start

# Verify it's running
kubectl cluster-info
```

#### For Docker Desktop Kubernetes:

```bash
# Check if Docker Desktop is running
docker ps

# Enable Kubernetes in Docker Desktop:
# 1. Open Docker Desktop
# 2. Go to Settings → Kubernetes
# 3. Check "Enable Kubernetes"
# 4. Click "Apply & Restart"
```

#### For kind (Kubernetes in Docker):

```bash
# Check if kind cluster exists
kind get clusters

# If no cluster, create one
kind create cluster --name zero-downtime

# Set kubectl context
kubectl cluster-info --context kind-zero-downtime
```

### Step 2: Verify kubectl Configuration

```bash
# Check current context
kubectl config current-context

# View all contexts
kubectl config get-contexts

# If context is wrong, switch to the correct one
kubectl config use-context minikube
# OR
kubectl config use-context docker-desktop
# OR
kubectl config use-context kind-zero-downtime
```

### Step 3: Test Connection

```bash
# Check if cluster is accessible
kubectl cluster-info

# Check nodes
kubectl get nodes

# Check if API server is responding
kubectl version
```

### Step 4: Apply Manifests (After Cluster is Running)

```bash
# Now apply your manifests
kubectl apply -f blue-green-deployment.yaml

# Verify deployment
kubectl get all
```

---

## 🚀 Quick Start Based on Your Setup

### Option 1: Using Minikube (Recommended for Learning)

```bash
# Install minikube (if not installed)
# For Ubuntu/WSL:
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube

# Start minikube
minikube start --driver=docker

# Verify
kubectl get nodes

# Apply your deployment
kubectl apply -f blue-green-deployment.yaml

# Access service
minikube service web-app-service --url
```

### Option 2: Using kind

```bash
# Install kind (if not installed)
curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.20.0/kind-linux-amd64
chmod +x ./kind
sudo mv ./kind /usr/local/bin/kind

# Create cluster
kind create cluster --name zero-downtime

# Verify
kubectl cluster-info --context kind-zero-downtime

# Apply deployment
kubectl apply -f blue-green-deployment.yaml
```

### Option 3: Using Docker Desktop Kubernetes

1. Open Docker Desktop
2. Settings → Kubernetes → Enable Kubernetes
3. Wait for Kubernetes to start (may take a few minutes)
4. Verify: `kubectl get nodes`
5. Apply: `kubectl apply -f blue-green-deployment.yaml`

---

## 🔍 Common Issues and Fixes

### Issue 1: Minikube not starting

```bash
# Delete and recreate
minikube delete
minikube start --driver=docker --force
```

### Issue 2: kubectl command not found

```bash
# Install kubectl (Ubuntu/WSL)
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
chmod +x kubectl
sudo mv kubectl /usr/local/bin/
```

### Issue 3: Wrong context

```bash
# Set correct context
kubectl config use-context minikube

# Or for kind
kubectl config use-context kind-zero-downtime
```

### Issue 4: Cluster exists but not responding

```bash
# For minikube
minikube stop
minikube start

# For kind
kind delete cluster --name zero-downtime
kind create cluster --name zero-downtime
```

---

## ✅ Verification Checklist

Run these commands to verify everything is working:

```bash
# 1. Check cluster status
kubectl cluster-info

# 2. Check nodes are ready
kubectl get nodes

# 3. Check you can create resources
kubectl create namespace test
kubectl delete namespace test

# 4. Now apply your manifests
kubectl apply -f blue-green-deployment.yaml
```

---

## 📝 Complete Working Example (Minikube)

```bash
# Step 1: Start minikube
minikube start

# Step 2: Wait for it to be ready (this may take 1-2 minutes)
kubectl wait --for=condition=Ready nodes --all --timeout=300s

# Step 3: Apply blue-green deployment
kubectl apply -f blue-green-deployment.yaml

# Step 4: Wait for pods to be ready
kubectl wait --for=condition=ready pod -l app=web-app --timeout=60s

# Step 5: Get service URL
minikube service web-app-service --url

# Step 6: Test the service
curl $(minikube service web-app-service --url)
```

---

## 🎯 What You Should See

After fixing the cluster connection, you should see:

```bash
$ kubectl apply -f blue-green-deployment.yaml
deployment.apps/web-app-blue created
deployment.apps/web-app-green created
service/web-app-service created

$ kubectl get pods
NAME                             READY   STATUS    RESTARTS   AGE
web-app-blue-xxxxxxxxx-xxxxx    1/1     Running   0          10s
web-app-blue-xxxxxxxxx-xxxxx    1/1     Running   0          10s
web-app-blue-xxxxxxxxx-xxxxx    1/1     Running   0          10s
web-app-green-xxxxxxxxx-xxxxx   1/1     Running   0          10s
web-app-green-xxxxxxxxx-xxxxx   1/1     Running   0          10s
web-app-green-xxxxxxxxx-xxxxx   1/1     Running   0          10s
```

---

## 💡 Recommendation

For this assignment, I recommend using **Minikube** because:

- ✅ Easy to install and use
- ✅ Works well in WSL2
- ✅ Good for learning
- ✅ Easy to access services with `minikube service` command

Start with:

```bash
minikube start
kubectl get nodes
```

If you see nodes in "Ready" status, your cluster is working! 🎉

---

## 🔴 Error: "Connection timed out" or "Connection refused" to localhost:30090

This happens when using **WSL/Linux** and trying to access NodePort services on `localhost`.

### ✅ Solutions:

#### Option 1: Use Minikube Service Command (Recommended)

```bash
# Get the URL for the service
minikube service web-app-service --url

# This will return something like: http://192.168.49.2:30090
# Use this URL instead of localhost:30090

# Test it
curl $(minikube service web-app-service --url)
```

#### Option 2: Use Minikube IP

```bash
# Get minikube IP
MINIKUBE_IP=$(minikube ip)
echo $MINIKUBE_IP

# Access service using minikube IP
curl http://$MINIKUBE_IP:30090
```

#### Option 3: Use Port Forwarding (Alternative)

```bash
# Port forward the service to localhost
kubectl port-forward svc/web-app-service 8080:80

# In another terminal, access via localhost
curl http://localhost:8080
```

#### Option 4: Use ClusterIP and Port Forward

If NodePort doesn't work, change service type:

```bash
# Edit the service
kubectl patch svc web-app-service -p '{"spec":{"type":"ClusterIP"}}'

# Port forward
kubectl port-forward svc/web-app-service 8080:80

# Access via localhost
curl http://localhost:8080
```

### 🎯 Quick Fix for Your Current Issue:

```bash
# 1. Get the minikube service URL
minikube service web-app-service --url

# 2. Copy the URL and use it (example: http://192.168.49.2:30090)
curl http://192.168.49.2:30090

# Or use this one-liner
curl $(minikube service web-app-service --url)
```

### 📝 Update Your Test Commands:

Instead of `http://localhost:30090`, use:

```bash
# For bash/WSL
MINIKUBE_IP=$(minikube ip)
curl http://$MINIKUBE_IP:30090

# Or use minikube service URL
curl $(minikube service web-app-service --url)
```

For continuous testing:

```bash
# Get service URL
SERVICE_URL=$(minikube service web-app-service --url)

# Run continuous test
while true; do
    curl -s $SERVICE_URL && echo " ✓" || echo " ✗"
    sleep 1
done
```
