Param(
  [int]$BackendPort = 8000,
  [int]$FrontendPort = 5173
)

$ErrorActionPreference = "Stop"

function Stop-PortProcess([int]$port) {
  $conns = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue
  if (-not $conns) {
    Write-Host "No listening process on port $port"
    return
  }

  $pids = $conns | Select-Object -ExpandProperty OwningProcess -Unique
  foreach ($pid in $pids) {
    try {
      Stop-Process -Id $pid -Force -ErrorAction Stop
      Write-Host "Stopped process $pid on port $port" -ForegroundColor Green
    } catch {
      Write-Host ("Failed to stop process {0} on port {1}: {2}" -f $pid, $port, $_.Exception.Message) -ForegroundColor Yellow
    }
  }
}

Stop-PortProcess -port $BackendPort
Stop-PortProcess -port $FrontendPort
