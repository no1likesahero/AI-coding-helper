# Find-DockerMsi.ps1 — locate Docker MSI registrations that block the
# Docker Desktop installer ("MSI installation detected" error).
#
# Usage (normal PowerShell, NOT an isolated/sandboxed shell; admin recommended):
#   powershell -ExecutionPolicy Bypass -File .\Find-DockerMsi.ps1
#
# Output: DisplayName, DisplayVersion, ProductCode (MSI GUID), UninstallString.
# Feed the ProductCode to Uninstall-And-Install-Docker.ps1.

$ErrorActionPreference = 'SilentlyContinue'

$guidPattern = '^\{[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}\}$'
$guidInText  = '\{[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}\}'

$hives = @(
  'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall',
  'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall',
  'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall'
)

$found = foreach ($hive in $hives) {
  Get-ChildItem $hive | ForEach-Object {
    $p = Get-ItemProperty $_.PSPath
    if ($p.DisplayName -match 'Docker') {
      # Product code: prefer the registry child-name GUID; fall back to any
      # GUID embedded in UninstallString (MsiExec.exe /I{GUID} /x{GUID}).
      $code = $null
      if ($_.PSChildName -match $guidPattern) { $code = $_.PSChildName }
      elseif ($p.UninstallString -match $guidInText) { $code = $Matches[0] }
      [PSCustomObject]@{
        DisplayName     = $p.DisplayName
        DisplayVersion  = $p.DisplayVersion
        ProductCode     = $code
        UninstallString = $p.UninstallString
        Hive            = $hive
      }
    }
  }
}

if (-not $found) {
  Write-Host 'No Docker entries found in the Uninstall registries of this shell.' -ForegroundColor Yellow
  Write-Host 'If the installer still reports an MSI, your shell view may be' -ForegroundColor Yellow
  Write-Host 'restricted — re-run from an elevated, non-isolated PowerShell.' -ForegroundColor Yellow
} else {
  $found | Format-List
  Write-Host 'Next: .\Uninstall-And-Install-Docker.ps1 -ProductCode "{the GUID above}"' -ForegroundColor Green
}

# Also probe common install locations (registration can outlive files or vice versa)
$paths = @(
  "$env:ProgramFiles\Docker",
  "${env:ProgramFiles(x86)}\Docker",
  "$env:LOCALAPPDATA\Docker",
  "$env:LOCALAPPDATA\Docker Desktop",
  "$env:APPDATA\Docker",
  "$env:ProgramData\Docker"
)
foreach ($path in $paths) {
  if (Test-Path $path) { Write-Host "Found directory: $path" -ForegroundColor Cyan }
}
