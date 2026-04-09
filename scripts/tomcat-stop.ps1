param(
  [Parameter(Mandatory=$false)]
  [string]$TomcatHome = "D:\apache-tomcat-10.1.52"
)

$ErrorActionPreference = 'Stop'

$shutdownBat = Join-Path $TomcatHome 'bin\shutdown.bat'
if (-not (Test-Path $shutdownBat)) {
  throw "Tomcat shutdown script not found: $shutdownBat"
}

Write-Host "Stopping Tomcat..."
& $shutdownBat | Out-Host

Start-Sleep -Seconds 2

$ports = @(8080, 8005, 8009)
foreach ($p in $ports) {
  $conns = Get-NetTCPConnection -LocalPort $p -State Listen -ErrorAction SilentlyContinue
  foreach ($c in $conns) {
    try {
      $proc = Get-Process -Id $c.OwningProcess -ErrorAction SilentlyContinue
      if ($proc -and $proc.ProcessName -match 'java') {
        Write-Host "Port $p still listening (PID $($proc.Id)). Stopping process..."
        Stop-Process -Id $proc.Id -Force
      }
    } catch {
      # ignore
    }
  }
}

Write-Host "Done."