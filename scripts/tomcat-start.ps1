param(
  [Parameter(Mandatory=$false)]
  [string]$TomcatHome = "D:\apache-tomcat-10.1.52",

  [Parameter(Mandatory=$false)]
  [string]$JavaHome = $env:JAVA_HOME,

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

$startupBat = Join-Path $TomcatHome 'bin\startup.bat'
if (-not (Test-Path $startupBat)) {
  throw "Tomcat startup script not found: $startupBat"
}

if ([string]::IsNullOrWhiteSpace($JavaHome)) {
  throw "JAVA_HOME is not set. Set it globally or pass -JavaHome."
}

$env:JAVA_HOME = $JavaHome
$env:CATALINA_HOME = $TomcatHome
$env:CATALINA_BASE = $TomcatHome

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

Write-Host "Starting Tomcat..."
& $startupBat | Out-Host

Write-Host "Tomcat starting. Check: http://localhost:8080/"
