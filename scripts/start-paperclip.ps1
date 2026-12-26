# Start Paperclip AI server for Quantum MechAI (loopback only)
$ErrorActionPreference = "Stop"

$PaperclipHome = "E:\paperclip\data"
$PaperclipBin  = "E:\paperclip\app\node_modules\.bin\paperclipai.cmd"
$LogDir        = "$PaperclipHome\instances\default\logs"
$LogFile       = "$LogDir\server-console.log"
$HealthUrl     = "http://127.0.0.1:3100/api/health"

New-Item -ItemType Directory -Force -Path $LogDir | Out-Null

# Check if already running
try {
    $health = Invoke-RestMethod -Uri $HealthUrl -TimeoutSec 2
    Write-Host "Paperclip is already running and healthy on http://127.0.0.1:3100"
    exit 0
} catch {
    # Not running yet
}

$env:PAPERCLIP_HOME = $PaperclipHome

# Embedded PostgreSQL refuses to run under an elevated Administrator token on Windows.
# If running elevated, drop privileges to Standard User (0x20000) via runas.exe.
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)

$InnerCmd      = "E:\paperclip\scripts\launch-paperclip-inner.cmd"

if ($isAdmin) {
    Write-Host "Elevated shell detected; launching Paperclip unprivileged (Standard User) for PostgreSQL & least-privilege security..."
    Start-Process -FilePath "runas.exe" -ArgumentList "/trustlevel:0x20000", "`"$InnerCmd`"" -WindowStyle Hidden
} else {
    Start-Process -FilePath "cmd.exe" -ArgumentList "/c", "`"$InnerCmd`"" -WindowStyle Hidden
}

Write-Host "Waiting for Paperclip server at $HealthUrl ..."
for ($i = 0; $i -lt 30; $i++) {
    Start-Sleep -Seconds 2
    try {
        $health = Invoke-RestMethod -Uri $HealthUrl -TimeoutSec 2
        Write-Host "Paperclip is UP and healthy! Dashboard: http://127.0.0.1:3100"
        $health | ConvertTo-Json -Depth 5
        exit 0
    } catch {
        # Keep waiting
    }
}

Write-Error "Paperclip failed to respond at $HealthUrl within 60s. Check $LogFile"
exit 1
