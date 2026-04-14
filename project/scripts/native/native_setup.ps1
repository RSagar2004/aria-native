Param(
  [string]$ProjectRoot = ".",
  [switch]$InstallBackendDeps,
  [switch]$InstallFrontendDeps,
  [switch]$RunIngestion,
  [string]$PythonCmd = "python",
  [string]$NpmCmd = "npm"
)

$ErrorActionPreference = "Stop"

function Step([string]$m) {
  Write-Host ""
  Write-Host ("==> {0}" -f $m) -ForegroundColor Cyan
}

function Require-Command([string]$cmd) {
  if (-not (Get-Command $cmd -ErrorAction SilentlyContinue)) {
    throw "Required command not found: $cmd"
  }
}

$root = (Resolve-Path $ProjectRoot).Path
$backendDir = Join-Path $root "backend"
$frontendDir = Join-Path $root "frontend"
$backendEnv = Join-Path $backendDir ".env"
$backendEnvExample = Join-Path $backendDir ".env.example"
$kbDir = Join-Path $backendDir "data/knowledge_base"
$kbFile = Join-Path $kbDir "rig_fault_logs.xlsx"

Step "Checking base tools"
Require-Command $PythonCmd
Require-Command $NpmCmd
Require-Command "alembic"
Write-Host "Python/NPM/Alembic found." -ForegroundColor Green

Step "Ensuring backend .env exists"
if (-not (Test-Path $backendEnv)) {
  if (-not (Test-Path $backendEnvExample)) {
    throw "Missing backend .env.example at $backendEnvExample"
  }
  Copy-Item -Force $backendEnvExample $backendEnv
  Write-Host "Created backend/.env from example." -ForegroundColor Yellow
}

Step "Ensuring data folders exist"
New-Item -ItemType Directory -Force -Path $kbDir | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $backendDir "data/chromadb") | Out-Null

if (-not (Test-Path $kbFile)) {
  Write-Host "Knowledge base file not found: $kbFile" -ForegroundColor Yellow
  Write-Host "Place the organization Excel file there before ingestion." -ForegroundColor Yellow
} else {
  Write-Host "Knowledge base file detected: $kbFile" -ForegroundColor Green
}

if ($InstallBackendDeps) {
  Step "Installing backend dependencies"
  Push-Location $backendDir
  try {
    & $PythonCmd -m pip install -r requirements.txt
  } finally {
    Pop-Location
  }
}

if ($InstallFrontendDeps) {
  Step "Installing frontend dependencies"
  Push-Location $frontendDir
  try {
    & $NpmCmd install
  } finally {
    Pop-Location
  }
}

Step "Running database migrations"
Push-Location $backendDir
try {
  alembic upgrade head
} finally {
  Pop-Location
}

Step "Seeding admin user (safe if already exists)"
Push-Location $backendDir
try {
  & $PythonCmd scripts/seed_admin.py
} finally {
  Pop-Location
}

if ($RunIngestion -and (Test-Path $kbFile)) {
  Step "Running knowledge base ingestion"
  Push-Location $backendDir
  try {
    & $PythonCmd scripts/ingest_knowledge_base.py
  } finally {
    Pop-Location
  }
}

Write-Host ""
Write-Host "Native setup completed." -ForegroundColor Green
Write-Host "Next: run scripts/native/native_start.ps1"
