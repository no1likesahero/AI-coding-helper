#requires -Version 5.1
<#
  Docker-Desktop-Diagnose.ps1
  Read-only diagnostic. Finds what is blocking a Docker Desktop install and why it exits.

  Run from an elevated PowerShell:
      powershell -ExecutionPolicy Bypass -File .\Docker-Desktop-Diagnose.ps1

  Switches:
      -NoSpinner   disable the per-step spinner (cleaner output for copy/paste)
      -LogHours N  how far back to search TEMP for installer logs (default 3)
#>

param(
    [switch]$NoSpinner,
    [int]$LogHours = 3
)

$ErrorActionPreference = 'Continue'

# ---------------------------------------------------------------- status bar
$script:Step   = 0
$script:Total  = 9
$script:T0     = Get-Date
$script:Frames = '|', '/', '-', '\'

function Step {
    param([string]$Title)
    $script:Step++
    $pct = [int](($script:Step / $script:Total) * 100)
    $el  = [int]((Get-Date) - $script:T0).TotalSeconds
    Write-Progress -Activity 'Docker Desktop Diagnose' `
                   -Status ("[{0}/{1}] {2}  -  {3}s" -f $script:Step, $script:Total, $Title, $el) `
                   -PercentComplete $pct
    Write-Host ''
    Write-Host ('[{0}/{1}] {2}' -f $script:Step, $script:Total, $Title) -ForegroundColor Cyan
    Write-Host ('      ' + ('-' * [Math]::Max(0, 60 - $Title.Length))) -ForegroundColor DarkGray
}

function Spinner {
    param([scriptblock]$ScriptBlock, [string]$Label = 'working')
    if ($NoSpinner) { return & $ScriptBlock }
    $job = $null
    try { $job = Start-Job -ScriptBlock $ScriptBlock } catch { return & $ScriptBlock }
    if (-not $job) { return & $ScriptBlock }

    $i = 0
    $sw = [Diagnostics.Stopwatch]::StartNew()
    while ($job.State -eq 'Running' -and $sw.Elapsed.TotalSeconds -lt 120) {
        $s = [int]$sw.Elapsed.TotalSeconds
        Write-Host ("`r      {0} {1}... {2}s" -f $script:Frames[$i % 4], $Label.PadRight(18), $s) -NoNewline -ForegroundColor DarkCyan
        Start-Sleep -Milliseconds 120
        $i++
    }
    Write-Host ('{0}' -f (' ' * 46)) -NoNewline
    Write-Host "`r" -NoNewline

    $out = $null
    try { $out = Receive-Job $job -ErrorAction SilentlyContinue } finally { Remove-Job $job -Force -ErrorAction SilentlyContinue }
    return $out
}

function Note { param([string]$m) Write-Host ("  {0}" -f $m) }
function Warn { param([string]$m) Write-Host ("  !! {0}" -f $m) -ForegroundColor Yellow }
function Good { param([string]$m) Write-Host ("  ok {0}" -f $m) -ForegroundColor Green }

# ---------------------------------------------------------------- 1. elevation
Step 'Elevation & identity'
$id    = [Security.Principal.WindowsIdentity]::GetCurrent()
$admin = (New-Object Security.Principal.WindowsPrincipal $id).IsInRole(
         [Security.Principal.WindowsBuiltInRole]::Administrator)
Note ("User : {0}" -f $id.Name)
Note ("Admin: {0}" -f $admin)
if (-not $admin) { Warn 'Re-run elevated - the install will fail without it.' }

# ---------------------------------------------------------------- 2. registry
Step 'Installed Docker-related products (registry scan)'
$keys = @(
  'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
  'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
)
$apps = Get-ItemProperty $keys -ErrorAction SilentlyContinue |
        Where-Object { $_.DisplayName -match 'Docker|Moby|toolbox' } |
        Select-Object DisplayName, DisplayVersion, PSChildName, UninstallString
if ($apps) { $apps | Format-List } else { Note 'none found' }

# ---------------------------------------------------------------- 3. services
Step 'Services'
$svc = Get-Service *docker* -ErrorAction SilentlyContinue
if ($svc) { $svc | Select-Object Name, Status, StartType | Format-Table -AutoSize }
else      { Note 'none' }

# ---------------------------------------------------------------- 4. leftovers
Step 'Leftover install paths'
$paths = @(
  "$env:ProgramFiles\Docker",
  "$env:ProgramFiles\Docker Desktop",
  "${env:ProgramFiles(x86)}\Docker",
  "$env:ProgramData\Docker",
  "$env:APPDATA\Docker",
  "$env:LOCALAPPDATA\Docker"
)
$found = $false
foreach ($p in $paths) {
  if (Test-Path $p) {
    $found = $true
    $n = (Get-ChildItem $p -Recurse -File -ErrorAction SilentlyContinue | Measure-Object).Count
    Warn ("PRESENT  {0}  ({1} files)" -f $p, $n)
  }
}
if (-not $found) { Good 'no leftover Docker paths' }

# ---------------------------------------------------------------- 5. wsl
Step 'WSL state'
Spinner { wsl --status }  | ForEach-Object { Note "$_" }
Note '--- distros ---'
$distros = Spinner { wsl -l -v }
$distros | ForEach-Object { Note "$_" }
if (-not ($distros -match 'docker-desktop')) {
  Warn "no 'docker-desktop' distro -> Docker Desktop is NOT installed"
}
Note '--- version ---'
Spinner { wsl --version } | ForEach-Object { Note "$_" }

# ---------------------------------------------------------------- 6. features
Step 'Windows features / virtualization'
$feat = Spinner {
  foreach ($f in 'Microsoft-Windows-Subsystem-Linux','VirtualMachinePlatform',
                 'Microsoft-Windows-Subsystem-Linux-Client') {
    $o = Get-WindowsOptionalFeature -Online -FeatureName $f -ErrorAction SilentlyContinue
    if ($o) { '{0,-45} {1}' -f $f, $o.State }
  }
}
$feat | ForEach-Object { Note $_ }

$cs = Get-CimInstance Win32_ComputerSystem
Note ("HypervisorPresent : {0}" -f $cs.HypervisorPresent)
if (-not $cs.HypervisorPresent) { Warn 'Hardware virtualization appears OFF - Docker Desktop will not install/run.' }
Note '--- hypervisorlaunchtype ---'
Spinner { bcdedit /enum "{current}" | Select-String -Pattern 'hypervisorlaunchtype' } |
  ForEach-Object { Note "$_" }

# ---------------------------------------------------------------- 7. os build
Step 'OS build'
$os = Get-CimInstance Win32_OperatingSystem
Note ("{0}  build {1}" -f $os.Caption, $os.BuildNumber)
if ([int]$os.BuildNumber -lt 19044) { Warn 'Docker Desktop 4.x needs Win10 21H2 (19044) or newer.' }
else { Good 'build is supported' }

# ---------------------------------------------------------------- 8. reboot
Step 'Pending reboot flags'
$flags = @(
 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending',
 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired',
 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\PendingFileRenameOperations'
)
$pending = $false
foreach ($k in $flags) {
  if (Test-Path $k) { Warn ("PENDING  {0}" -f $k); $pending = $true }
}
if (-not $pending) { Good 'no pending reboot' }

# ---------------------------------------------------------------- 9. logs
Step ("Installer logs (last {0}h)" -f $LogHours)
$cut  = (Get-Date).AddHours(-$LogHours)
$logs = Spinner {
  Get-ChildItem $env:TEMP -Recurse -Include *.log,*.txt -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -match 'ocker' -and $_.LastWriteTime -gt $using:cut } |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 5
}
if ($logs) {
  $logs | Select-Object FullName, LastWriteTime, Length | Format-Table -AutoSize
  $newest = $logs[0].FullName
  Write-Host ('  --- last 60 lines of ' + $logs[0].Name + ' ---') -ForegroundColor Yellow
  Get-Content $newest -Tail 60
} else {
  Warn ("no Docker logs in {0} from the last {1}h - re-run the installer, then re-check" -f $env:TEMP, $LogHours)
}

$winget = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.DesktopAppInstaller_8wekyb3d8bbwe\LocalState\DiagOutputDir'
if (Test-Path $winget) {
  Note '--- winget DiagOutputDir ---'
  Get-ChildItem $winget -Filter *.log -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending | Select-Object -First 3 Name, LastWriteTime | Format-Table -AutoSize
}

# ---------------------------------------------------------------- done
Write-Progress -Activity 'Docker Desktop Diagnose' -Completed
$total = [int]((Get-Date) - $script:T0).TotalSeconds
Write-Host ''
Write-Host ('Completed {0}/{1} steps in {2}s. Paste the whole output back.' -f $script:Step, $script:Total, $total) -ForegroundColor Green
