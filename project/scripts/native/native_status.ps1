Param(
  [int]$BackendPort = 8000,
  [int]$FrontendPort = 5173
)

$ErrorActionPreference = "Stop"

Write-Host "Port status:" -ForegroundColor Cyan
$backendConn = Get-NetTCPConnection -LocalPort $BackendPort -State Listen -ErrorAction SilentlyContinue
$frontendConn = Get-NetTCPConnection -LocalPort $FrontendPort -State Listen -ErrorAction SilentlyContinue

if ($backendConn) {
  $pid = $backendConn[0].OwningProcess
  Write-Host "Backend listening on $BackendPort (PID: $pid)" -ForegroundColor Green
} else {
  Write-Host "Backend not listening on $BackendPort" -ForegroundColor Yellow
}

if ($frontendConn) {
  $pid = $frontendConn[0].OwningProcess
  Write-Host "Frontend listening on $FrontendPort (PID: $pid)" -ForegroundColor Green
} else {
  Write-Host "Frontend not listening on $FrontendPort" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "HTTP probes:" -ForegroundColor Cyan
try {
  $health = Invoke-RestMethod -Uri "http://localhost:$BackendPort/health" -Method Get -TimeoutSec 5
  Write-Host "Backend health: $($health.status)" -ForegroundColor Green
} catch {
  Write-Host "Backend health endpoint not reachable." -ForegroundColor Yellow
}

try {
  $resp = Invoke-WebRequest -Uri "http://localhost:$FrontendPort" -Method Get -TimeoutSec 5
  Write-Host "Frontend reachable (HTTP $($resp.StatusCode))" -ForegroundColor Green
} catch {
  Write-Host "Frontend endpoint not reachable." -ForegroundColor Yellow
}
