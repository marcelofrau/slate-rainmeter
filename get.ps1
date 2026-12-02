# Slate one-line installer. Run in PowerShell (any version):
#   irm https://raw.githubusercontent.com/marcelofrau/slate-rainmeter/main/get.ps1 | iex
# Downloads the latest Slate source, then starts the guided installer (install.ps1). Read it first if you like.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$dir = Join-Path $env:TEMP 'slate-install'
if (Test-Path $dir) { Remove-Item $dir -Recurse -Force }
New-Item -ItemType Directory $dir -Force | Out-Null
$zip = Join-Path $dir 'slate.zip'
Write-Host 'Downloading Slate...'
Invoke-WebRequest 'https://github.com/marcelofrau/slate-rainmeter/archive/refs/heads/main.zip' -OutFile $zip -UseBasicParsing
Expand-Archive $zip $dir -Force
$src = Get-ChildItem $dir -Directory | Select-Object -First 1

# Child process so the machine's execution policy cannot block install.ps1; prefer PowerShell 7 when present.
$ps = if (Get-Command pwsh.exe -ErrorAction SilentlyContinue) { 'pwsh.exe' } else { 'powershell.exe' }
& $ps -NoProfile -ExecutionPolicy Bypass -File (Join-Path $src.FullName 'install.ps1')