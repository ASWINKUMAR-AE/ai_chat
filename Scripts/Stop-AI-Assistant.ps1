# Stop-AI-Assistant.ps1 - Stops ONLY Ollama and Web Chat processes started from F:\AI-Workspace\
$ErrorActionPreference = "Continue"
$Root = "F:\AI-Workspace"
$OllamaPidFile = "$Root\Ollama\Data\ollama.pid"
$ChatPidFile = "$Root\Temp\chat-server.pid"

Write-Host "Stopping workspace-owned processes..." -ForegroundColor Cyan

# Stop local Web Chat server PID
if (Test-Path $ChatPidFile) {
    $chatPid = (Get-Content $ChatPidFile -ErrorAction SilentlyContinue | Select-Object -First 1).Trim()
    if ($chatPid -match '^\d+$') {
        $cp = Get-Process -Id ([int]$chatPid) -ErrorAction SilentlyContinue
        if ($cp) {
            Write-Host "  Stopping Chat Server PID $($cp.Id)"
            Stop-Process -Id $cp.Id -Force
        }
    }
    Remove-Item $ChatPidFile -Force -ErrorAction SilentlyContinue
}

# Stop Ollama PID recorded by this workspace
if (Test-Path $OllamaPidFile) {
    $recordedPid = (Get-Content $OllamaPidFile -ErrorAction SilentlyContinue | Select-Object -First 1).Trim()
    if ($recordedPid -match '^\d+$') {
        $p = Get-Process -Id ([int]$recordedPid) -ErrorAction SilentlyContinue
        if ($p -and $p.Path -and $p.Path.StartsWith("$Root\Ollama\Runtime\", [StringComparison]::OrdinalIgnoreCase)) {
            Write-Host "  Stopping Ollama PID $($p.Id) ($($p.Path))"
            Stop-Process -Id $p.Id -Force
        }
    }
    Remove-Item $OllamaPidFile -Force -ErrorAction SilentlyContinue
}

Get-Process -Name "ollama" -ErrorAction SilentlyContinue | ForEach-Object {
    try {
        if ($_.Path -and $_.Path.StartsWith("$Root\Ollama\Runtime\", [StringComparison]::OrdinalIgnoreCase)) {
            Write-Host "  Stopping Ollama PID $($_.Id) ($($_.Path))"
            Stop-Process -Id $_.Id -Force
        }
    } catch {}
}

Write-Host "[OK] Workspace processes stopped." -ForegroundColor Green
