# Start-Ollama.ps1 - Starts the portable Ollama server strictly inside F:\AI-Workspace\
# Uses process-scoped environment variables only. Never modifies system env vars.
param(
    [string]$BindHost = "127.0.0.1",
    [int]$Port = 11434,
    [int]$TimeoutSeconds = 45
)

$ErrorActionPreference = "Stop"
$Root = "F:\AI-Workspace"
$OllamaExe = "$Root\Ollama\Runtime\ollama.exe"
$ModelsDir = "$Root\Ollama\Models"
$DataDir = "$Root\Ollama\Data"
$LogsDir = "$Root\Ollama\Logs"
$TempDir = "$Root\Temp"
$PidFile = "$DataDir\ollama.pid"

if (-not (Test-Path "$Root\")) {
    throw "F:\AI-Workspace is not accessible. Ensure the F: drive is connected."
}
if (-not (Test-Path $OllamaExe)) {
    throw "Portable Ollama binary not found at $OllamaExe"
}

foreach ($d in @($ModelsDir, $DataDir, "$DataDir\LocalAppData", "$DataDir\AppData", $LogsDir, $TempDir)) {
    if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }
}

$ApiBase = "http://${BindHost}:${Port}"

# Check if already running and healthy
try {
    $ver = Invoke-RestMethod -Uri "$ApiBase/api/version" -TimeoutSec 2 -ErrorAction Stop
    Write-Host "[OK] Ollama is already running at $ApiBase (version $($ver.version))." -ForegroundColor Green
    exit 0
} catch {}

# Check if another unrelated service holds the port
$portBusy = Test-NetConnection -ComputerName $BindHost -Port $Port -InformationLevel Quiet -WarningAction SilentlyContinue
if ($portBusy) {
    throw "Port $Port on $BindHost is occupied by another service. Use a different -Port (do not terminate unrelated services)."
}

# Process-scoped environment variables (F:\ only)
$env:OLLAMA_MODELS = $ModelsDir
$env:OLLAMA_HOST = "${BindHost}:${Port}"
$env:OLLAMA_ORIGINS = "http://127.0.0.1:*,http://localhost:*"
$env:OLLAMA_KEEP_ALIVE = "5m"
$env:OLLAMA_MAX_LOADED_MODELS = "1"
$env:OLLAMA_NUM_PARALLEL = "1"
$env:OLLAMA_NO_CLOUD = "1"
$env:TEMP = $TempDir
$env:TMP = $TempDir
$env:HOME = $DataDir
$env:USERPROFILE = $DataDir
$env:LOCALAPPDATA = "$DataDir\LocalAppData"
$env:APPDATA = "$DataDir\AppData"

$OutLog = "$LogsDir\ollama-server.out.log"
$ErrLog = "$LogsDir\ollama-server.err.log"

Write-Host "Starting portable Ollama server at $ApiBase..." -ForegroundColor Cyan
Write-Host "  OLLAMA_MODELS = $env:OLLAMA_MODELS"
Write-Host "  OLLAMA_NO_CLOUD = $env:OLLAMA_NO_CLOUD"

$proc = Start-Process -FilePath $OllamaExe -ArgumentList "serve" `
    -RedirectStandardOutput $OutLog -RedirectStandardError $ErrLog `
    -WindowStyle Hidden -PassThru

$proc.Id | Out-File -FilePath $PidFile -Encoding ascii -Force

$ready = $false
for ($i = 0; $i -lt $TimeoutSeconds; $i++) {
    Start-Sleep -Seconds 1
    if ($proc.HasExited) {
        throw "Ollama server exited prematurely with code $($proc.ExitCode). Check $ErrLog"
    }
    try {
        $ver = Invoke-RestMethod -Uri "$ApiBase/api/version" -TimeoutSec 2 -ErrorAction Stop
        Write-Host "[OK] Ollama server ready (PID $($proc.Id), version $($ver.version))." -ForegroundColor Green
        $ready = $true
        break
    } catch {}
}

if (-not $ready) {
    throw "Timed out waiting for Ollama API at $ApiBase after ${TimeoutSeconds}s. Check $ErrLog"
}
