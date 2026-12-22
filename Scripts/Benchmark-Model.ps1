# Benchmark-Model.ps1 - Runs repeatable warm inference timing tests against local Ollama API
param(
    [string]$Model = "qwen3-vl:2b",
    [string]$Endpoint = "http://127.0.0.1:11434",
    [int]$Runs = 3
)

$ErrorActionPreference = "Stop"
$prompts = @(
    "Reply with exactly: READY",
    "List three desktop UI actions in JSON array format: click, type, scroll.",
    "What is 125 multiplied by 8? Answer with the number only."
)

Write-Host "=== Benchmarking $Model at $Endpoint ($Runs warm runs) ===" -ForegroundColor Cyan
$results = @()

for ($i = 0; $i -lt $Runs; $i++) {
    $prompt = $prompts[$i % $prompts.Count]
    $body = @{
        model = $Model
        messages = @(@{ role = "user"; content = $prompt })
        stream = $false
        think = $false
        options = @{ temperature = 0; num_predict = 64 }
    } | ConvertTo-Json -Depth 5

    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    $resp = Invoke-RestMethod -Uri "$Endpoint/api/chat" -Method Post -ContentType "application/json" -Body $body -TimeoutSec 120
    $sw.Stop()

    $evalSec = if ($resp.eval_duration -gt 0) { $resp.eval_duration / 1e9 } else { 0 }
    $tps = if ($evalSec -gt 0) { [math]::Round($resp.eval_count / $evalSec, 2) } else { 0 }
    $loadMs = [math]::Round(($resp.load_duration / 1e6), 1)
    $row = [PSCustomObject]@{
        Run = $i + 1
        WallMs = $sw.ElapsedMilliseconds
        LoadMs = $loadMs
        EvalTokens = $resp.eval_count
        TokensPerSec = $tps
        Response = ($resp.message.content -replace "`r|`n", " ").Trim()
    }
    $results += $row
}

$results | Format-Table -AutoSize
$avgTps = [math]::Round(($results | Measure-Object -Property TokensPerSec -Average).Average, 2)
$avgWall = [math]::Round(($results | Measure-Object -Property WallMs -Average).Average, 0)
Write-Host "Average TPS: $avgTps tok/s | Average Wall Latency: $avgWall ms" -ForegroundColor Green
