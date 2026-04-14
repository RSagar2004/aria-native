Param(
  [string]$ProjectRoot = ".",
  [string]$PythonCmd = "python",
  [string]$NpmCmd = "npm",
  [int]$BackendPort = 8000,
  [int]$FrontendPort = 5173
)

$ErrorActionPreference = "Stop"

function Step([string]$m) {
  Write-Host ""
  Write-Host ("==> {0}" -f $m) -ForegroundColor Cyan
}

$root = (Resolve-Path $ProjectRoot).Path
$backendDir = Join-Path $root "backend"
$frontendDir = Join-Path $root "frontend"

Step "Checking Ollama reachability"
try {
  $null = Invoke-RestMethod -Uri "http://localhost:11434/api/tags" -Method Get -TimeoutSec 8
  Write-Host "Ollama reachable at http://localhost:11434" -ForegroundColor Green
} catch {
  Write-Host "Ollama not reachable. Start Ollama first." -ForegroundColor Yellow
}

Step "Starting backend in new terminal"
$backendCmd = "cd `"$backendDir`"; $PythonCmd -m uvicorn app.main:app --host 0.0.0.0 --port $BackendPort --reload"
Start-Process powershell -ArgumentList "-NoExit", "-Command", $backendCmd

Step "Starting frontend in new terminal"
$frontendCmd = "cd `"$frontendDir`"; $NpmCmd run dev -- --host --port $FrontendPort"
Start-Process powershell -ArgumentList "-NoExit", "-Command", $frontendCmd

Write-Host ""
Write-Host "Native services launched." -ForegroundColor Green
Write-Host "Frontend: http://localhost:$FrontendPort"
Write-Host "Backend:  http://localhost:$BackendPort"
