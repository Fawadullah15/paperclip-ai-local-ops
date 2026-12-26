# Stop Paperclip AI server and embedded PostgreSQL cleanly
$ErrorActionPreference = "SilentlyContinue"

$stopped = $false

# Find Paperclip node processes
$procs = Get-CimInstance Win32_Process | Where-Object {
    $_.CommandLine -match 'paperclipai|E:\\paperclip\\app'
}
foreach ($p in $procs) {
    Write-Host "Stopping Paperclip process PID $($p.ProcessId) ($($p.Name))..."
    Stop-Process -Id $p.ProcessId -Force -ErrorAction SilentlyContinue
    $stopped = $true
}

# Find embedded postgres processes tied to E:\paperclip\data
$pgProcs = Get-CimInstance Win32_Process | Where-Object {
    $_.CommandLine -match 'E:\\paperclip\\data' -or $_.CommandLine -match '54329'
}
foreach ($p in $pgProcs) {
    Write-Host "Stopping embedded Postgres process PID $($p.ProcessId) ($($p.Name))..."
    Stop-Process -Id $p.ProcessId -Force -ErrorAction SilentlyContinue
    $stopped = $true
}

if (-not $stopped) {
    Write-Host "No running Paperclip processes found."
} else {
    Start-Sleep -Seconds 2
    Write-Host "Paperclip stopped."
}
