param(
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

$ErrorActionPreference = "Stop"

$proj   = "D:\Animeworld"
$tomcat = "D:\apache-tomcat-10.1.52"

function Assert-PathExists([string]$path, [string]$label) {
  if (!(Test-Path $path)) {
    throw "$label not found: $path"
  }
}

Assert-PathExists $proj   'Project folder'
Assert-PathExists $tomcat 'Tomcat folder'
Assert-PathExists (Join-Path $tomcat 'bin\startup.bat') 'Tomcat startup script'

foreach ($tool in @('javac','jar')) {
  if (!(Get-Command $tool -ErrorAction SilentlyContinue)) {
    throw "Required tool '$tool' not found on PATH. Install JDK 17 and reopen PowerShell so javac/jar are available."
  }
}

# --- Stop Tomcat (ignore if already stopped)
try { & "$tomcat\bin\shutdown.bat" | Out-Null } catch {}
Start-Sleep -Seconds 2

# --- Free ports (8080 + 8005)
function Kill-Port([int]$port) {
  $line = (netstat -ano | findstr ":$port" | Select-Object -First 1)
  if ($line) {
    $procId = ($line -split "\s+")[-1]
    if ($procId -match "^\d+$" -and $procId -ne '0') {
      try {
        taskkill /PID $procId /F | Out-Null
      } catch {
        Write-Host "Port $port cleanup: PID $procId already exited."
      }
    }
  }
}
Kill-Port 8080
Kill-Port 8005
Start-Sleep -Seconds 2

# --- Ensure MySQL JDBC driver exists in WEB-INF/lib
$lib = Join-Path $proj "src\main\webapp\WEB-INF\lib"
$mysqlJar = Join-Path $lib "mysql-connector-j-8.0.31.jar"
if (!(Test-Path $mysqlJar)) {
  Write-Host "Downloading mysql-connector-j-8.0.31.jar ..."
  iwr "https://repo1.maven.org/maven2/com/mysql/mysql-connector-j/8.0.31/mysql-connector-j-8.0.31.jar" -OutFile $mysqlJar
}

# --- Compile Java sources (so code changes take effect)
$srcRoot = Join-Path $proj "src\main\java"
$outDir  = Join-Path $proj "build\classes"
New-Item -ItemType Directory -Path $outDir -Force | Out-Null
Remove-Item (Join-Path $outDir '*') -Recurse -Force -ErrorAction SilentlyContinue

$javaFiles = Get-ChildItem $srcRoot -Recurse -Filter *.java | ForEach-Object { $_.FullName }
if ($javaFiles.Count -eq 0) {
  throw "No .java files found under $srcRoot"
}

$compileCp = @(
  (Join-Path $tomcat 'lib\*'),
  (Join-Path $proj 'src\main\webapp\WEB-INF\lib\*')
) -join ';'

Write-Host "Compiling Java sources ($($javaFiles.Count) files)..."
$sourcesFile = Join-Path $outDir "_javac_sources.txt"
[System.IO.File]::WriteAllLines($sourcesFile, $javaFiles)

javac -encoding UTF-8 -source 17 -target 17 -cp $compileCp -d $outDir "@$sourcesFile"
if ($LASTEXITCODE -ne 0) {
  throw "javac failed (exit code $LASTEXITCODE). Fix compilation errors above, then re-run deploy."
}

Remove-Item $sourcesFile -Force -ErrorAction SilentlyContinue

# --- Build WAR from project webapp + compiled classes
$stage = Join-Path $proj "_war_stage"
Remove-Item $stage -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Path $stage | Out-Null

Copy-Item (Join-Path $proj "src\main\webapp\*") $stage -Recurse -Force
New-Item -ItemType Directory -Path (Join-Path $stage "WEB-INF\classes") -Force | Out-Null
Copy-Item (Join-Path $proj "build\classes\*") (Join-Path $stage "WEB-INF\classes") -Recurse -Force

$war = Join-Path $proj "EazyDeals.war"
Remove-Item $war -Force -ErrorAction SilentlyContinue
Push-Location $stage
jar -cf $war .
Pop-Location
if ($LASTEXITCODE -ne 0) {
  throw "jar failed (exit code $LASTEXITCODE)."
}

# --- Deploy + clear JSP cache
Copy-Item $war (Join-Path $tomcat "webapps\EazyDeals.war") -Force
Remove-Item (Join-Path $tomcat "webapps\EazyDeals") -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item (Join-Path $tomcat "work\Catalina\localhost\EazyDeals") -Recurse -Force -ErrorAction SilentlyContinue

# --- Start Tomcat
$env:CATALINA_HOME = $tomcat
$env:CATALINA_BASE = $tomcat

if (-not [string]::IsNullOrWhiteSpace($SmtpUser))      { $env:EAZYDEALS_SMTP_USER = $SmtpUser }
if (-not [string]::IsNullOrWhiteSpace($SmtpPass))      { $env:EAZYDEALS_SMTP_PASS = $SmtpPass }
if (-not [string]::IsNullOrWhiteSpace($SmtpFrom))      { $env:EAZYDEALS_SMTP_FROM = $SmtpFrom }
if (-not [string]::IsNullOrWhiteSpace($SmtpHost))      { $env:EAZYDEALS_SMTP_HOST = $SmtpHost }
if (-not [string]::IsNullOrWhiteSpace($SmtpPort))      { $env:EAZYDEALS_SMTP_PORT = $SmtpPort }
if (-not [string]::IsNullOrWhiteSpace($SmtpStartTls))  { $env:EAZYDEALS_SMTP_STARTTLS = $SmtpStartTls }
if (-not [string]::IsNullOrWhiteSpace($SmtpSsl))       { $env:EAZYDEALS_SMTP_SSL = $SmtpSsl }
if (-not [string]::IsNullOrWhiteSpace($SmtpDebug))     { $env:EAZYDEALS_SMTP_DEBUG = $SmtpDebug }
if (-not [string]::IsNullOrWhiteSpace($SmtpTimeoutMs)) { $env:EAZYDEALS_SMTP_TIMEOUT_MS = $SmtpTimeoutMs }
if (-not [string]::IsNullOrWhiteSpace($LogOtp))        { $env:EAZYDEALS_LOG_OTP = $LogOtp }

Write-Host "SMTP env summary:"
Write-Host ("  EAZYDEALS_SMTP_USER set: {0}" -f (-not [string]::IsNullOrWhiteSpace($env:EAZYDEALS_SMTP_USER)))
Write-Host ("  EAZYDEALS_SMTP_PASS set: {0}" -f (-not [string]::IsNullOrWhiteSpace($env:EAZYDEALS_SMTP_PASS)))
Write-Host ("  EAZYDEALS_SMTP_HOST: {0}" -f ($(if ([string]::IsNullOrWhiteSpace($env:EAZYDEALS_SMTP_HOST)) { "smtp.gmail.com (default)" } else { $env:EAZYDEALS_SMTP_HOST })))
Write-Host ("  EAZYDEALS_SMTP_PORT: {0}" -f ($(if ([string]::IsNullOrWhiteSpace($env:EAZYDEALS_SMTP_PORT)) { "587 (default)" } else { $env:EAZYDEALS_SMTP_PORT })))
Write-Host ("  EAZYDEALS_SMTP_STARTTLS: {0}" -f ($(if ([string]::IsNullOrWhiteSpace($env:EAZYDEALS_SMTP_STARTTLS)) { "true (default)" } else { $env:EAZYDEALS_SMTP_STARTTLS })))
Write-Host ("  EAZYDEALS_SMTP_SSL: {0}" -f ($(if ([string]::IsNullOrWhiteSpace($env:EAZYDEALS_SMTP_SSL)) { "false (default)" } else { $env:EAZYDEALS_SMTP_SSL })))

& "$tomcat\bin\startup.bat" | Out-Null

Start-Sleep -Seconds 5
try {
  $status = (Invoke-WebRequest -UseBasicParsing 'http://localhost:8080/EazyDeals/' ).StatusCode
  Write-Host "App is up: http://localhost:8080/EazyDeals/ (HTTP $status)"
} catch {
  Write-Host "Started Tomcat, but app check failed: $($_.Exception.Message)"
}

Start-Process "http://localhost:8080/EazyDeals/"
