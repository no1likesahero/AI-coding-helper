# Uninstall-And-Install-Docker.ps1
# 1) Uninstall the blocking Docker Desktop MSI  2) clean app leftovers
# 3) install Docker Desktop via winget.
#
# Usage (elevated PowerShell):
#   .\Uninstall-And-Install-Docker.ps1 -ProductCode '{GUID-FROM-Find-DockerMsi.ps1}'
# Optional switches:
#   -SkipWinget        uninstall + cleanup only
#   -RemoveProgramData ALSO delete $env:ProgramData\Docker  (DELETES Docker
#                      Desktop's WSL data: images, volumes, containers!)

param(
  [Parameter(Mandatory = $true)][string]$ProductCode,
  [switch]$SkipWinget,
  [switch]$RemoveProgramData
)

$ErrorActionPreference = 'Stop'

if ($ProductCode -notmatch '^\{[0-9A-Fa-f]{8}-([0-9A-Fa-f]{4}-){3}[0-9A-Fa-f]{12}\}$') {
  throw "ProductCode does not look like an MSI GUID: $ProductCode"
}

Write-Host "Uninstalling MSI product $ProductCode ..."
$log = Join-Path $env:TEMP 'docker-msi-uninstall.log'
$p = Start-Process msiexec.exe -ArgumentList @('/x', $ProductCode, '/qb*', '/norestart', '/L*v', $log) -Wait -PassThru
Write-Host "msiexec exit code: $($p.ExitCode)  (log: $log)"
# 0 = success; 3010 = success, reboot required; 1605 = product not installed
if ($p.ExitCode -eq 3010) { Write-Host 'Reboot required before reinstalling.' -ForegroundColor Yellow }
if ($p.ExitCode -eq 1605) { Write-Host 'Product code not found in this shell — try an elevated shell or re-run Find-DockerMsi.ps1.' -ForegroundColor Yellow }

# Clean user/app-level leftovers (safe: no engine data here)
$leftovers = @(
  "$env:ProgramFiles\Docker",
  "$env:LOCALAPPDATA\Docker",
  "$env:LOCALAPPDATA\Docker Desktop",
  "$env:APPDATA\Docker"
)
foreach ($path in $leftovers) {
  if (Test-Path $path) {
    Write-Host "Removing leftover: $path"
    Remove-Item -Recurse -Force $path
  }
}

if ($RemoveProgramData) {
  $pd = "$env:ProgramData\Docker"
  if (Test-Path $pd) {
    Write-Warning "Deleting $pd — this removes Docker Desktop's WSL data (images/volumes)!"
    Remove-Item -Recurse -Force $pd
  }
}

if (-not $SkipWinget) {
  Write-Host 'Installing Docker Desktop via winget ...'
  winget install -e --id Docker.DockerDesktop --accept-package-agreements --accept-source-agreements
} else {
  Write-Host 'Skipping winget install (-SkipWinget).'
}

Write-Host @"

Done. After install:
  1. Docker Desktop > Settings > Resources > WSL > enable integration for your Ubuntu distro
  2. In WSL: docker context ls   (check the Desktop context vs your native docker-ce)
  3. In WSL: docker version      (client/server should match)
"@ -ForegroundColor Green
