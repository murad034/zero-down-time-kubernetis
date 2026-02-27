param(
    [string]$Url = "http://localhost:30090",
    [int]$DurationSeconds = 300,
    [int]$IntervalMs = 500
)

$ErrorCount = 0
$SuccessCount = 0
$StartTime = Get-Date

Write-Host "Starting zero-downtime test..." -ForegroundColor Cyan
Write-Host "URL: $Url" -ForegroundColor Cyan
Write-Host "Duration: $DurationSeconds seconds" -ForegroundColor Cyan
Write-Host "Interval: $IntervalMs ms" -ForegroundColor Cyan
Write-Host ("=" * 80) -ForegroundColor Cyan

while (((Get-Date) - $StartTime).TotalSeconds -lt $DurationSeconds) {
    try {
        $response = Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 2
        $SuccessCount++
        Write-Host "$(Get-Date -Format 'HH:mm:ss.fff') ✓ Success ($($response.StatusCode))" -ForegroundColor Green
    } catch {
        $ErrorCount++
        Write-Host "$(Get-Date -Format 'HH:mm:ss.fff') ✗ FAILED: $($_.Exception.Message)" -ForegroundColor Red
    }
    Start-Sleep -Milliseconds $IntervalMs
}

Write-Host ("=" * 80) -ForegroundColor Cyan
Write-Host "Test completed!" -ForegroundColor Cyan
Write-Host "Total requests: $($SuccessCount + $ErrorCount)" -ForegroundColor White
Write-Host "Successful: $SuccessCount" -ForegroundColor Green
Write-Host "Failed: $ErrorCount" -ForegroundColor Red
$AvailabilityPercent = [math]::Round(($SuccessCount / ($SuccessCount + $ErrorCount)) * 100, 2)
Write-Host "Availability: $AvailabilityPercent%" -ForegroundColor $(if ($AvailabilityPercent -eq 100) { "Green" } else { "Yellow" })
