# Quick Fix Script for Windows
# Run this in PowerShell

Write-Host "🔧 Fixing deployment and accessing services..." -ForegroundColor Cyan

# Step 1: Delete existing deployment
Write-Host "`n1. Cleaning up existing deployment..." -ForegroundColor Yellow
kubectl delete -f blue-green-deployment.yaml 2>$null

# Step 2: Check cluster
Write-Host "`n2. Checking Kubernetes cluster..." -ForegroundColor Yellow
$context = kubectl config current-context
Write-Host "Current context: $context" -ForegroundColor Green

# Step 3: Reapply deployment
Write-Host "`n3. Applying blue-green deployment..." -ForegroundColor Yellow
kubectl apply -f blue-green-deployment.yaml

# Step 4: Wait a bit for pods to start
Write-Host "`n4. Waiting for pods to start (30 seconds)..." -ForegroundColor Yellow
Start-Sleep -Seconds 30

# Step 5: Check pod status
Write-Host "`n5. Checking pod status..." -ForegroundColor Yellow
kubectl get pods -l app=web-app

# Step 6: Set up port forwarding
Write-Host "`n6. Setting up port forwarding..." -ForegroundColor Yellow
Write-Host "Opening port forwarding in a new window..." -ForegroundColor Cyan
Write-Host "The service will be available at: http://localhost:8080" -ForegroundColor Green

# Create a script to run port forwarding
$portForwardScript = @"
Write-Host "Port forwarding active on http://localhost:8080" -ForegroundColor Green
Write-Host "Press Ctrl+C to stop" -ForegroundColor Yellow
kubectl port-forward svc/web-app-service 8080:80
"@

Set-Content -Path "port-forward.ps1" -Value $portForwardScript

# Start port forwarding in new window
Start-Process powershell -ArgumentList "-NoExit", "-File", "port-forward.ps1"

Start-Sleep -Seconds 3

# Step 7: Test the service
Write-Host "`n7. Testing the service..." -ForegroundColor Yellow
Start-Sleep -Seconds 2

try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080" -UseBasicParsing -TimeoutSec 5
    Write-Host "✓ Service is responding!" -ForegroundColor Green
    Write-Host "Response: $($response.Content)" -ForegroundColor Cyan
} catch {
    Write-Host "Service not ready yet. Try: curl http://localhost:8080" -ForegroundColor Yellow
}

Write-Host "`n✅ Setup complete!" -ForegroundColor Green
Write-Host "`nAccess the service at: http://localhost:8080" -ForegroundColor Cyan
Write-Host "`nTo test Blue-Green deployment:" -ForegroundColor Yellow
Write-Host "  1. Open http://localhost:8080 in your browser" -ForegroundColor White
Write-Host "  2. Run: kubectl patch service web-app-service -p '{`"spec`":{`"selector`":{`"version`":`"green`"}}}'" -ForegroundColor White
Write-Host "  3. Refresh browser - version should change!" -ForegroundColor White
