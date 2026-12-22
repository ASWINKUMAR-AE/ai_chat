# Check-Hardware.ps1 - Detects actual hardware and saves JSON/info under F:\AI-Workspace\Reports
$ErrorActionPreference = "Continue"
$Root = "F:\AI-Workspace"
$Llmfit = "$Root\LLMFit\Runtime\llmfit-v1.1.26-x86_64-pc-windows-msvc\llmfit.exe"

$env:TEMP = "$Root\Temp"
$env:TMP = "$Root\Temp"

$cs = Get-CimInstance Win32_ComputerSystem
$cpu = Get-CimInstance Win32_Processor
$os = Get-CimInstance Win32_OperatingSystem
$gpu = Get-CimInstance Win32_VideoController
$volF = Get-Volume -DriveLetter F

$report = [ordered]@{
    timestamp = (Get-Date -Format "o")
    manufacturer = $cs.Manufacturer
    model = $cs.Model
    os = "$($os.Caption) $($os.OSArchitecture) (Build $($os.BuildNumber))"
    cpu_name = $cpu.Name
    physical_cores = $cpu.NumberOfCores
    logical_processors = $cpu.NumberOfLogicalProcessors
    total_ram_gb = [math]::Round($cs.TotalPhysicalMemory / 1GB, 2)
    available_ram_gb = [math]::Round($os.FreePhysicalMemory / 1MB, 2)
    gpu_name = ($gpu | Select-Object -First 1).Name
    gpu_driver = ($gpu | Select-Object -First 1).DriverVersion
    f_drive_filesystem = $volF.FileSystem
    f_drive_size_gb = [math]::Round($volF.Size / 1GB, 2)
    f_drive_free_gb = [math]::Round($volF.SizeRemaining / 1GB, 2)
}

$report | ConvertTo-Json -Depth 4 | Out-File -FilePath "$Root\Reports\Hardware-Report.json" -Encoding utf8
Write-Host ($report | ConvertTo-Json -Depth 4)

if (Test-Path $Llmfit) {
    Write-Host "`n--- LLMFit System Detection ---" -ForegroundColor Cyan
    & $Llmfit system
}
