param(
  [Parameter(Mandatory=$false)]
  [string]$TomcatHome = "D:\apache-tomcat-10.1.52",

  [Parameter(Mandatory=$false)]
  [string]$ContextName = "EazyDeals"
)

$ErrorActionPreference = 'Stop'

$workDir = Join-Path $TomcatHome 'work'
$tempDir = Join-Path $TomcatHome 'temp'
$webappsDir = Join-Path $TomcatHome 'webapps'

Write-Host "Cleaning Tomcat cache and deployed app: $ContextName"

# Stop first (best effort)
try {
  & (Join-Path $PSScriptRoot 'tomcat-stop.ps1') -TomcatHome $TomcatHome | Out-Host
} catch {
  Write-Host "Stop failed/ignored: $($_.Exception.Message)"
}

# Delete compiled JSP cache
if (Test-Path $workDir) { Remove-Item $workDir -Recurse -Force }
if (Test-Path $tempDir) { Remove-Item $tempDir -Recurse -Force }
New-Item -ItemType Directory -Force -Path $workDir | Out-Null
New-Item -ItemType Directory -Force -Path $tempDir | Out-Null

# Remove exploded app + war (Tomcat will redeploy)
$exploded = Join-Path $webappsDir $ContextName
$war = Join-Path $webappsDir ($ContextName + '.war')
if (Test-Path $exploded) { Remove-Item $exploded -Recurse -Force }
if (Test-Path $war) { Remove-Item $war -Force }

Write-Host "Done."