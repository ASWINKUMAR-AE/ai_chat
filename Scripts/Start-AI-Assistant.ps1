# Start-AI-Assistant.ps1 - Starts local Ollama + Web Chat UI (http://127.0.0.1:8080/) strictly on F:\AI-Workspace
param(
    [string]$Model = "qwen3-vl:2b",
    [string]$BindHost = "127.0.0.1",
    [int]$Port = 11434,
    [int]$ChatPort = 8080
)

$ErrorActionPreference = "Stop"
$Root = "F:\AI-Workspace"
$Scripts = "$Root\Scripts"
$ApiBase = "http://${BindHost}:${Port}"

Write-Host "=== Local AI Chat (Ollama on F:\ Only) ===" -ForegroundColor Cyan

if (-not (Test-Path "$Root\")) {
    Write-Host "[ERROR] F:\AI-Workspace is not accessible. Connect drive F: and retry." -ForegroundColor Red
    exit 1
}

if (-not (Test-Path "$Root\Ollama\Runtime\ollama.exe")) {
    Write-Host "[ERROR] Missing portable Ollama at $Root\Ollama\Runtime\ollama.exe" -ForegroundColor Red
    exit 1
}

foreach ($d in @("$Root\Ollama\Models", "$Root\Ollama\Logs", "$Root\Temp", "$Root\Cache")) {
    if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }
}

# Start portable Ollama if not already running
& "$Scripts\Start-Ollama.ps1" -BindHost $BindHost -Port $Port
if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERROR] Failed to start Ollama server." -ForegroundColor Red
    exit 1
}

# Verify model exists
try {
    $tags = Invoke-RestMethod -Uri "$ApiBase/api/tags" -TimeoutSec 5 -ErrorAction Stop
    $found = $tags.models | Where-Object { $_.name -eq $Model }
    if (-not $found) {
        Write-Host "[ERROR] Model '$Model' not found in Ollama ($ApiBase)." -ForegroundColor Red
        exit 1
    }
    Write-Host "[OK] Model '$Model' ready ($([math]::Round($found.size / 1GB, 2)) GB on F:\)." -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Could not query ${ApiBase}/api/tags: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Start clean local AI Web Chat on port 8080 & open in default browser
& "$Scripts\Start-Chat-Server.ps1" -BindHost $BindHost -Port $ChatPort
Write-Host "[OK] Local AI Chat is ready at http://${BindHost}:${ChatPort}/" -ForegroundColor Green
