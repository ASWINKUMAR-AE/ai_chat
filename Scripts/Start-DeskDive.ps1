# Start-DeskDive.ps1 - Starts DeskDive v0.4.2 using F:\AI-Workspace configuration
# Uses process-scoped environment variables only. Leaves DeskDive source untouched.
param(
    [ValidateSet("ui", "run", "doctor", "self-check")]
    [string]$Mode = "ui",
    [switch]$TextOnly
)

$ErrorActionPreference = "Stop"
$Root = "F:\AI-Workspace"
$DeskDiveExe = "$Root\DeskDive\Runtime\deskdive.exe"
$ConfigFile = "$Root\DeskDive\Config\deskdive.toml"
$DataDir = "$Root\DeskDive\Data"
$TempDir = "$Root\Temp"
$CacheDir = "$Root\Cache"

if (-not (Test-Path "$Root\")) {
    throw "F:\AI-Workspace is not accessible. Ensure the F: drive is connected."
}
if (-not (Test-Path $DeskDiveExe)) {
    throw "DeskDive executable not found at $DeskDiveExe"
}
if (-not (Test-Path $ConfigFile)) {
    throw "DeskDive config not found at $ConfigFile"
}

foreach ($d in @($DataDir, "$DataDir\Screenshots", "$DataDir\Recordings", "$DataDir\LocalAppData", "$DataDir\AppData", $TempDir, $CacheDir)) {
    if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }
}

# Process-scoped environment variables (F:\ only)
$env:TEMP = $TempDir
$env:TMP = $TempDir
$env:HOME = $DataDir
$env:USERPROFILE = $DataDir
$env:XDG_CONFIG_HOME = "$Root\DeskDive\Config"
$env:XDG_DATA_HOME = $DataDir
$env:XDG_CACHE_HOME = $CacheDir
$env:LOCALAPPDATA = "$DataDir\LocalAppData"
$env:APPDATA = "$DataDir\AppData"

$ddArgs = @("--config", $ConfigFile, $Mode)
if ($Mode -eq "run" -and $TextOnly) {
    $ddArgs += "--text-only"
}

Write-Host "Launching DeskDive ($Mode) with config $ConfigFile..." -ForegroundColor Cyan
& $DeskDiveExe @ddArgs
