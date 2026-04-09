param(
  [Parameter(Mandatory=$false)]
  [string]$ProjectWebRoot = "D:\Animeworld\src\main\webapp",

  [Parameter(Mandatory=$false)]
  [string]$TomcatHome = "D:\apache-tomcat-10.1.52",

  [Parameter(Mandatory=$false)]
  [string]$ContextName = "EazyDeals",

  [Parameter(Mandatory=$false)]
  [string]$SmtpUser,

  [Parameter(Mandatory=$false)]
  [string]$SmtpPass,

  [Parameter(Mandatory=$false)]
  [string]$SmtpFrom,

  [Parameter(Mandatory=$false)]
  [string]$SmtpHost,

  [Parameter(Mandatory=$false)]
  [string]$SmtpPort,

  [Parameter(Mandatory=$false)]
  [string]$SmtpStartTls,

  [Parameter(Mandatory=$false)]
  [string]$SmtpSsl,

  [Parameter(Mandatory=$false)]
  [string]$SmtpDebug,

  [Parameter(Mandatory=$false)]
  [string]$SmtpTimeoutMs,

  [Parameter(Mandatory=$false)]
  [string]$LogOtp
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path $ProjectWebRoot)) {
  throw "Project web root not found: $ProjectWebRoot"
}

$projectRoot = (Resolve-Path (Join-Path $ProjectWebRoot '..\..\..')).Path
$srcRoot = Join-Path $projectRoot 'src\main\java'
$buildOut = Join-Path $projectRoot 'build\classes'

if (-not (Test-Path $srcRoot)) {
  throw "Java source root not found: $srcRoot"
}

if (-not (Get-Command javac -ErrorAction SilentlyContinue)) {
  throw "Required tool 'javac' not found on PATH. Install JDK 17 and reopen PowerShell."
}

$dest = Join-Path (Join-Path $TomcatHome 'webapps') $ContextName

Write-Host "Deploying exploded webapp to: $dest"

# Stop + clean cache + remove old deployment
& (Join-Path $PSScriptRoot 'tomcat-clean.ps1') -TomcatHome $TomcatHome -ContextName $ContextName | Out-Host

# Copy web content
New-Item -ItemType Directory -Force -Path $dest | Out-Null
Copy-Item -Path (Join-Path $ProjectWebRoot '*') -Destination $dest -Recurse -Force

# Compile Java classes for JSP imports and servlet runtime.
New-Item -ItemType Directory -Force -Path $buildOut | Out-Null
Remove-Item (Join-Path $buildOut '*') -Recurse -Force -ErrorAction SilentlyContinue

$javaFiles = Get-ChildItem $srcRoot -Recurse -Filter *.java | ForEach-Object { $_.FullName }
if ($javaFiles.Count -eq 0) {
  throw "No .java files found under $srcRoot"
}

$compileCp = @(
  (Join-Path $TomcatHome 'lib\*'),
  (Join-Path $ProjectWebRoot 'WEB-INF\lib\*')
) -join ';'

Write-Host "Compiling Java sources ($($javaFiles.Count) files)..."
$sourcesFile = Join-Path $buildOut '_javac_sources.txt'
[System.IO.File]::WriteAllLines($sourcesFile, $javaFiles)

javac -encoding UTF-8 -source 17 -target 17 -cp $compileCp -d $buildOut "@$sourcesFile"
if ($LASTEXITCODE -ne 0) {
  throw "javac failed (exit code $LASTEXITCODE). Fix compilation errors above, then rerun deploy."
}

Remove-Item $sourcesFile -Force -ErrorAction SilentlyContinue

$destClasses = Join-Path $dest 'WEB-INF\classes'
New-Item -ItemType Directory -Force -Path $destClasses | Out-Null
Copy-Item -Path (Join-Path $buildOut '*') -Destination $destClasses -Recurse -Force

# Ensure upload folder exists for runtime (for images)
New-Item -ItemType Directory -Force -Path (Join-Path $dest 'Product_imgs') | Out-Null

Write-Host "Starting Tomcat..."
& (Join-Path $PSScriptRoot 'tomcat-start.ps1') -TomcatHome $TomcatHome -SmtpUser $SmtpUser -SmtpPass $SmtpPass -SmtpFrom $SmtpFrom -SmtpHost $SmtpHost -SmtpPort $SmtpPort -SmtpStartTls $SmtpStartTls -SmtpSsl $SmtpSsl -SmtpDebug $SmtpDebug -SmtpTimeoutMs $SmtpTimeoutMs -LogOtp $LogOtp | Out-Host

Write-Host "App URL: http://localhost:8080/$ContextName/"