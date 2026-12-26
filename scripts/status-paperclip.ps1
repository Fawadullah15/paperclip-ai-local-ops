# Check Paperclip AI server status
$HealthUrl = "http://127.0.0.1:3100/api/health"
try {
    $health = Invoke-RestMethod -Uri $HealthUrl -TimeoutSec 3
    Write-Host "STATUS: RUNNING"
    $health | ConvertTo-Json -Depth 5
} catch {
    Write-Host "STATUS: STOPPED (cannot reach $HealthUrl)"
    exit 1
}
