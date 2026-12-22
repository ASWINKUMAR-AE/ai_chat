# Health-Check.ps1 - Verifies Ollama API, selected model, DeskDive, LLMFit, and RAM headroom
param(
    [string]$Endpoint = "http://127.0.0.1:11434",
    [string]$Model = "qwen3-vl:2b"
)

$ErrorActionPreference = "Continue"
$Root = "F:\AI-Workspace"

Write-Host "=== AI Workspace Health Check ===" -ForegroundColor Cyan

# F: drive
if (Test-Path "$Root\") {
    $freeGB = [math]::Round((Get-PSDrive F).Free / 1GB, 2)
    Write-Host "[PASS] F:\AI-Workspace accessible ($freeGB GB free)" -ForegroundColor Green
} else {
    Write-Host "[FAIL] F:\AI-Workspace inaccessible" -ForegroundColor Red
}

# RAM
$os = Get-CimInstance Win32_OperatingSystem
$availGB = [math]::Round($os.FreePhysicalMemory / 1MB, 2)
Write-Host "[INFO] Available RAM: $availGB GB / $([math]::Round($os.TotalVisibleMemorySize / 1MB, 2)) GB"

# Executables
foreach ($item in @(
    @{ Name = "DeskDive"; Path = "$Root\DeskDive\Runtime\deskdive.exe" },
    @{ Name = "LLMFit";   Path = "$Root\LLMFit\Runtime\llmfit-v1.1.26-x86_64-pc-windows-msvc\llmfit.exe" },
    @{ Name = "Ollama";   Path = "$Root\Ollama\Runtime\ollama.exe" }
)) {
    if (Test-Path $item.Path) {
        Write-Host "[PASS] $($item.Name) binary present" -ForegroundColor Green
    } else {
        Write-Host "[FAIL] $($item.Name) binary missing: $($item.Path)" -ForegroundColor Red
    }
}

# Ollama API
try {
    $ver = Invoke-RestMethod -Uri "$Endpoint/api/version" -TimeoutSec 3 -ErrorAction Stop
    Write-Host "[PASS] Ollama API responding at $Endpoint (v$($ver.version))" -ForegroundColor Green
    $tags = Invoke-RestMethod -Uri "$Endpoint/api/tags" -TimeoutSec 3 -ErrorAction Stop
    if ($tags.models | Where-Object { $_.name -eq $Model }) {
        Write-Host "[PASS] Model '$Model' is available" -ForegroundColor Green
    } else {
        Write-Host "[WARN] Model '$Model' not found in Ollama" -ForegroundColor Yellow
    }
} catch {
    Write-Host "[WARN] Ollama API not running at $Endpoint" -ForegroundColor Yellow
}

# DeskDive source integrity
if (Test-Path "$Root\DeskDive\Source\.git") {
    $dirty = git -c safe.directory=F:/AI-Workspace/DeskDive/Source -C "$Root\DeskDive\Source" status --porcelain
    if (-not $dirty) {
        Write-Host "[PASS] DeskDive source tree is clean (unmodified)" -ForegroundColor Green
    } else {
        Write-Host "[FAIL] DeskDive source tree has modifications!" -ForegroundColor Red
    }
}
