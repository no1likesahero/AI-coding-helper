#Requires -Version 5.1
<#
  Validate-WslDesktop.ps1 — full validation of the WSL Ubuntu + xrdp (port 3390)
  + Keploy stack described in docs/guides/xrdp-auth-and-keploy-github.md.
  Read-only: yes, unless -Fix is passed (then it may start xrdp).
  Admin: not required.
  Run with:  Run-Validate-WslDesktop.cmd   (double-click)
        or:  powershell -NoProfile -ExecutionPolicy Bypass -File .\Validate-WslDesktop.ps1

  Exit codes (per docs/guides/powershell-fault-tolerance.md):
    0 = all checks passed
    1 = one or more checks failed
    3 = prerequisite missing (wsl.exe or the distro is not installed)
    4 = bad arguments (e.g. placeholder left in -Distro)
#>

[CmdletBinding()]
param(
    [string]$Distro  = 'Ubuntu',   # WSL distro name (wsl -l -q)
    [string]$RdpPort = '3390',     # xrdp listening port inside WSL
    [switch]$Fix                 # best-effort: enable+start xrdp if inactive
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$ProgressPreference    = 'SilentlyContinue'

$script:ExitCode = 0
$script:Results  = New-Object System.Collections.ArrayList
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$trans = Join-Path $env:TEMP "Validate-WslDesktop-$stamp.log"
try { Start-Transcript -Path $trans -Append -ErrorAction Stop } catch { $trans = $null }

function Add-Check {
    param([string]$Name, [bool]$Ok, [string]$Detail = '', [string]$Hint = '')
    $status = if ($Ok) { 'PASS' } else { 'FAIL' }
    [void]$script:Results.Add([pscustomobject]@{ Check = $Name; Status = $status; Detail = $Detail })
    Write-Host ("[{0}] {1}" -f $status, $Name) -ForegroundColor $(if ($Ok) { 'Green' } else { 'Red' })
    if ($Detail) { Write-Host ("       {0}" -f $Detail) -ForegroundColor DarkGray }
    if (-not $Ok -and $Hint) { Write-Host ("       fix: {0}" -f $Hint) -ForegroundColor Yellow }
}

function Invoke-Wsl {
    param([Parameter(Mandatory)][string]$CommandLine)
    $out = & wsl.exe -d $Distro -- bash -lc $CommandLine 2>&1
    $rc   = $LASTEXITCODE
    $text = ((($out | Out-String) -replace "`0", '')).Trim()   # wsl.exe emits UTF-16
    return [pscustomobject]@{ Rc = $rc; Out = $text }
}

function Test-PortLocal {
    param([int]$Port, [int]$TimeoutMs = 2000)
    $cl = New-Object System.Net.Sockets.TcpClient
    try {
        $ok = $cl.ConnectAsync('127.0.0.1', $Port).Wait($TimeoutMs)
        return $ok
    } catch { return $false } finally { $cl.Close() }
}

try {
    # ---- argument guards (fail loudly on placeholders, never guess) ----
    if ($Distro  -match '[<>]' -or $RdpPort -match '[<>]') {
        throw "Placeholder left in arguments (-Distro '$Distro', -RdpPort '$RdpPort'). Supply real values." 
    }
    if ($RdpPort -notmatch '^\d+$') { throw "-RdpPort must be a number, got '$RdpPort'." }

    Write-Host "=== Validate-WslDesktop === distro=$Distro rdpPort=$RdpPort fix=$($Fix.IsPresent)"
    Write-Host ''

    # ---- prerequisite: wsl.exe present ----
    if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) {
        Write-Host 'PREREQ MISSING: wsl.exe not found.' -ForegroundColor Red
        Write-Host 'Install WSL from an elevated PowerShell:  wsl --install' -ForegroundColor Yellow
        $script:ExitCode = 3
    }
    else {
        # ---- check 1: distro registered ----
        $listRaw = & wsl.exe -l -q 2>&1
        $list = ((($listRaw | Out-String) -replace "`0", '') -replace "`r`n", ', ').Trim().Trim(',').Trim()
        if ($LASTEXITCODE -ne 0) { throw "'wsl -l -q' failed (exit $LASTEXITCODE). Output: $list" }
        $registered = ($list -split ',') | Where-Object { $_.Trim() -ieq $Distro }
        Add-Check 'WSL distro registered' ([bool]$registered) "installed: $list" `
            "wsl --install -d $Distro"

        if ($registered) {
            # ---- check 2: distro boots and runs commands (also wakes the VM) ----
            $r = Invoke-Wsl 'echo ok'
            Add-Check 'Distro executes commands' ($r.Rc -eq 0 -and $r.Out -eq 'ok') $r.Out `
                "open the $Distro app once, then re-run"

            if ($r.Rc -eq 0 -and $r.Out -eq 'ok') {
                # ---- identity (informational) ----
                $who = Invoke-Wsl 'whoami'
                Write-Host ("[INFO] Linux user in use: {0}" -f $who.Out) -ForegroundColor Cyan

                # ---- check 3: xrdp installed ----
                $x = Invoke-Wsl 'command -v xrdp'
                Add-Check 'xrdp installed' ($x.Rc -eq 0) $x.Out "sudo apt install -y xrdp"

                # ---- check 4: xrdp session file ----
                $xs = Invoke-Wsl 'cat ~/.xsession 2>/dev/null'
                Add-Check '~/.xsession is xfce4-session' ($xs.Out -eq 'xfce4-session') (
                    if ($xs.Out) { $xs.Out } else { '(missing)' }) `
                    "echo xfce4-session > ~/.xsession"

                # ---- check 5: xrdp service active ----
                $svc = Invoke-Wsl 'systemctl is-active xrdp'
                $active = ($svc.Out -eq 'active')
                if (-not $active -and $Fix) {
                    Write-Host '       -Fix: attempting sudo systemctl enable --now xrdp ...' -ForegroundColor DarkGray
                    $fx = Invoke-Wsl 'sudo -n systemctl enable --now xrdp'
                    if ($fx.Rc -ne 0) {
                        Write-Host ("       -Fix failed (exit {0}): {1}" -f $fx.Rc, $fx.Out) -ForegroundColor Yellow
                        Write-Host '       run manually inside Ubuntu: sudo systemctl enable --now xrdp' -ForegroundColor Yellow
                    }
                    $svc = Invoke-Wsl 'systemctl is-active xrdp'
                    $active = ($svc.Out -eq 'active')
                }
                Add-Check 'xrdp service active' $active $svc.Out `
                    "sudo systemctl enable --now xrdp   (or re-run with -Fix)"

                # ---- check 6: port listening inside WSL ----
                $ss = Invoke-Wsl "ss -tln | grep -q ':$RdpPort '"
                Add-Check "port $RdpPort listening (inside WSL)" ($ss.Rc -eq 0) '' `
                    'usually fixed by check 5 (xrdp active)'

                # ---- check 7: port reachable from Windows ----
                $reach = Test-PortLocal -Port ([int]$RdpPort)
                Add-Check "port $RdpPort reachable from Windows (127.0.0.1)" $reach '' `
                    'WSL was asleep or xrdp down; re-run after starting Ubuntu'

                # ---- check 8: Keploy CLI installed ----
                $kp = Invoke-Wsl 'command -v keploy && keploy version 2>/dev/null | head -n1'
                Add-Check 'Keploy CLI installed' ($kp.Rc -eq 0) $kp.Out `
                    'curl -sS --fail -L https://keploy.io/install.sh | bash'

                # ---- check 9: Keploy signed in ----
                if ($kp.Rc -eq 0) {
                    $lg = Invoke-Wsl 'keploy login --show'
                    Add-Check 'Keploy signed in' ($lg.Rc -eq 0 -and $lg.Out) (
                        if ($lg.Out) { $lg.Out } else { 'no session' }) `
                        'keploy login   (opens browser; sign in with GitHub, approve code)'
                }
            }
        }
    }
}
catch {
    Write-Host ''
    Write-Host 'FAILED' -ForegroundColor Red
    Write-Host ("  {0}" -f $_.Exception.Message) -ForegroundColor Red
    Write-Host ("  at {0}:{1}" -f $_.InvocationInfo.ScriptName, $_.InvocationInfo.ScriptLineNumber)
    $script:ExitCode = 1
}
finally {
    # ---- summary table ----
    if ($script:Results.Count -gt 0) {
        Write-Host ''
        Write-Host '=== Summary ===' -ForegroundColor Cyan
        $script:Results | Format-Table -AutoSize | Out-String | Write-Host
        $fails = @($script:Results | Where-Object { $_.Status -eq 'FAIL' }).Count
        if ($fails -gt 0 -and $script:ExitCode -eq 0) { $script:ExitCode = 1 }
        Write-Host ("Result: {0} passed, {1} failed" -f ($script:Results.Count - $fails), $fails) `
            -ForegroundColor $(if ($fails -eq 0) { 'Green' } else { 'Red' })
        Write-Host 'Connect with Remote Desktop (mstsc) to: localhost:' $RdpPort
    }
    if ($trans) {
        Stop-Transcript | Out-Null
        Write-Host ("Log: {0}" -f $trans) -ForegroundColor DarkGray
    }
    exit $script:ExitCode
}
