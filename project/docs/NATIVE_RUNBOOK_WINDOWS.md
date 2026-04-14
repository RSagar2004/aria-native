# ARIA v2 Native Windows Runbook (No Docker)

Use this when Docker Desktop is unavailable and you need to run directly on Windows.

## Prerequisites

1. Python environment (recommended: conda Python 3.11)
2. PostgreSQL running on `localhost:5432`
3. Redis running on `localhost:6379`
4. Ollama running on `localhost:11434` with `llama3` model
5. Node.js + npm installed

## One-time setup

1) Create backend `.env`:
- Copy `backend/.env.example` to `backend/.env`
- Update DB credentials (`DATABASE_URL`)

2) Place organization KB file at:
- `backend/data/knowledge_base/rig_fault_logs.xlsx`

3) Run native setup script:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/native/native_setup.ps1 -InstallBackendDeps -InstallFrontendDeps -RunIngestion
```

## Start services

```powershell
powershell -ExecutionPolicy Bypass -File scripts/native/native_start.ps1
```

This opens two terminals:
- backend: `http://localhost:8000`
- frontend: `http://localhost:5173`

## Check status

```powershell
powershell -ExecutionPolicy Bypass -File scripts/native/native_status.ps1
```

## Stop services

```powershell
powershell -ExecutionPolicy Bypass -File scripts/native/native_stop.ps1
```

## Notes

- First login admin credentials (seed script):
  - Username: `admin`
  - Password: `admin123`
- First login enforces password change.
