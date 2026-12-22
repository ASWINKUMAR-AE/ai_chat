# Verify-Storage.ps1 - Audits F:\AI-Workspace storage footprint and checks for symlinks/junctions
$ErrorActionPreference = "Continue"
$Root = "F:\AI-Workspace"

Write-Host "=== Storage Compliance Audit ===" -ForegroundColor Cyan

# Check folder sizes
$folders = @("DeskDive\Source", "DeskDive\Runtime", "DeskDive\Config", "DeskDive\Data", "DeskDive\Logs",
             "LLMFit\Runtime", "LLMFit\Reports", "LLMFit\Config",
             "Ollama\Runtime", "Ollama\Models", "Ollama\Config", "Ollama\Data", "Ollama\Logs",
             "Voice", "Cache", "Temp", "Downloads", "Scripts", "Reports", "Documentation")

$rows = foreach ($rel in $folders) {
    $full = Join-Path $Root $rel
    if (Test-Path $full) {
        $bytes = (Get-ChildItem $full -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
        [PSCustomObject]@{
            Folder = $rel
            Exists = $true
            SizeMB = [math]::Round(($bytes / 1MB), 2)
        }
    } else {
        [PSCustomObject]@{ Folder = $rel; Exists = $false; SizeMB = 0 }
    }
}
$rows | Format-Table -AutoSize

# Check for reparse points (symlinks/junctions)
$reparse = Get-ChildItem $Root -Recurse -Force -ErrorAction SilentlyContinue | Where-Object { $_.Attributes -band [IO.FileAttributes]::ReparsePoint }
if ($reparse) {
    Write-Host "[WARN] Reparse points detected:" -ForegroundColor Yellow
    $reparse | Select-Object FullName, Attributes, LinkTarget | Format-Table -AutoSize
} else {
    Write-Host "[PASS] No symlinks or junctions redirecting outside F:\AI-Workspace." -ForegroundColor Green
}

# Check C:\ user profile for default .ollama / .config\deskdive artifacts created accidentally
foreach ($p in @("$env:USERPROFILE\.ollama", "$env:USERPROFILE\.config\deskdive", "$env:LOCALAPPDATA\Ollama")) {
    if (Test-Path $p) {
        Write-Host "[INFO] Path exists outside F:\: $p" -ForegroundColor Yellow
    } else {
        Write-Host "[PASS] Absent outside F:\: $p" -ForegroundColor Green
    }
}
