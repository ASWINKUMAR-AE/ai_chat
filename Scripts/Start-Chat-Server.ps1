# Start-Chat-Server.ps1 - Serves clean Local AI Chat UI on http://127.0.0.1:8080/
param(
    [string]$BindHost = "127.0.0.1",
    [int]$Port = 8080,
    [switch]$NoBrowser
)

$ErrorActionPreference = "Stop"
$Root = "F:\AI-Workspace"
$HtmlPath = "$Root\Testing\Local-AI-Chat.html"
$PidFile = "$Root\Temp\chat-server.pid"
$Url = "http://${BindHost}:${Port}/"

if (-not (Test-Path $HtmlPath)) {
    throw "HTML chat file not found at $HtmlPath"
}

if (Test-Path $PidFile) {
    $oldPid = (Get-Content $PidFile -ErrorAction SilentlyContinue | Select-Object -First 1).Trim()
    if ($oldPid -match '^\d+$') {
        Stop-Process -Id ([int]$oldPid) -Force -ErrorAction SilentlyContinue
    }
    Remove-Item $PidFile -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 300
}

$serverScript = @"
`$listener = New-Object System.Net.HttpListener
`$listener.Prefixes.Add('$Url')
`$listener.Start()
while (`$listener.IsListening) {
    try {
        `$ctx = `$listener.GetContext()
        `$bytes = [IO.File]::ReadAllBytes('$HtmlPath')
        `$ctx.Response.ContentType = 'text/html; charset=utf-8'
        `$ctx.Response.ContentLength64 = `$bytes.Length
        `$ctx.Response.OutputStream.Write(`$bytes, 0, `$bytes.Length)
        `$ctx.Response.Close()
    } catch {}
}
"@

$encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($serverScript))
$proc = Start-Process -FilePath "powershell.exe" `
    -ArgumentList "-NoProfile", "-WindowStyle", "Hidden", "-EncodedCommand", $encoded `
    -WindowStyle Hidden -PassThru

$proc.Id | Out-File -FilePath $PidFile -Encoding ascii -Force

for ($i = 0; $i -lt 12; $i++) {
    Start-Sleep -Milliseconds 250
    if (Test-NetConnection -ComputerName $BindHost -Port $Port -InformationLevel Quiet -WarningAction SilentlyContinue) {
        break
    }
}

Write-Host "[OK] Local AI Chat running at $Url (PID $($proc.Id))" -ForegroundColor Green
if (-not $NoBrowser) {
    Start-Process $Url
}
