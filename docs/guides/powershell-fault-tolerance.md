# Fault-Tolerant PowerShell — Click-to-Run & Copy-Paste

## Goal

Make a PowerShell diagnostic/install script that a reader can **run by
double-clicking**, **copy-paste as a single line**, or **run from a terminal**
— and that fails loudly, logs what happened, and leaves no half-applied state.

Every command in Toolwisz docs must survive all three delivery methods. If a
snippet only works when pasted into a specific shell at a specific prompt, it
is not done.

---

## Why this section exists (observed failures, not hypotheticals)

| # | What happened | Root cause |
|---|---------------|------------|
| 1 | A bash script pasted into PowerShell produced ~200 lines of parse errors (`set -uo pipefail` → `Set-Variable`, `[[ ]]` → *"Missing '(' after 'if'"*) | Wrong shell. No guard detected it. |
| 2 | A multi-line PowerShell block pasted at the `>>` continuation prompt executed **out of order** | Console continuation mangled the paste order. |
| 3 | `powershell -File .\Script.ps1` → *"The argument ... does not exist"* | Relative path resolved against the caller's CWD, not the script's folder. |
| 4 | Right-click → *Run with PowerShell* flashed and closed | No `pause`; execution policy blocked it; no window persistence. |

Rules below exist to prevent each of these.

---

## Placeholder convention

Docs use angle-bracket placeholders. They are **never** real identifiers.

| Placeholder | Meaning |
|-------------|---------|
| `<HOSTNAME>` | Windows host machine name |
| `<USERNAME>` | WSL/Unix user account name |
| `<SRC_DIR>` | Docker Engine source clone (default `~/src/docker/docker`) |
| `<BUNDLE_DIR>` | Exported engine binaries (default `~/src/docker/bundles`) |
| `<GUID>` | MSI product code, e.g. `{XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX}` |
| `<SCRIPT_DIR>` | Directory the script file lives in |

**Rule:** a reader must be able to copy a block verbatim and have it fail
*loudly and safely* rather than silently act on a placeholder. Never leave a
placeholder inside a command that mutates state without a check.

---

## The five rules

1. **One statement per line.** Never hand a reader a multi-line block for the
   `>>` prompt. Either it is one line, or it is a file.
2. **Declare the shell in the fence.** ```` ```powershell ```` vs ```` ```bash ````.
   A bash fence on a PowerShell page causes failure #1.
3. **Resolve paths to the script, not the caller.** Always `%~dp0` (cmd) or
   `$PSScriptRoot` (PowerShell). Failure #3.
4. **Fail fast, fail visibly.** `$ErrorActionPreference = 'Stop'`, non-zero
   exit code, and a `pause` on any click-to-run path. Failure #4.
5. **Log everything.** `Start-Transcript` so the reader has evidence to share.

---

## Part 1 — Click-to-run wrapper (`.cmd`)

Save next to the `.ps1` as `Run-<Name>.cmd`. Double-click runs it.

```cmd
@echo off
setlocal EnableExtensions
title <SCRIPT_NAME>

rem --- fix for failure #3: run from the script's own folder ---
cd /d "%~dp0"

rem --- fix for failure #4: refuse to run under a blocking policy ---
powershell -NoProfile -Command "if ((Get-ExecutionPolicy -Scope Process) -eq 'Restricted') { exit 1 }" || (
  echo Execution policy is blocking this script.
  echo Right-click the .cmd and choose "Run as administrator", or re-run
  echo from PowerShell with:
  echo   powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0<Name>.ps1"
  pause
  exit /b 3
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0<Name>.ps1" %*
set "RC=%ERRORLEVEL%"

echo.
echo ============================================================
echo  Exit code: %RC%
if not "%RC%"=="0" echo  The script did not complete successfully.
echo  Log saved under: %TEMP%
echo ============================================================
echo.

rem --- fix for failure #4: keep the window open ---
pause
endlocal & exit /b %RC%
```

**Optional: self-elevate.** Add near the top if the script needs admin:

```cmd
net session >nul 2>&1
if errorlevel 1 (
  echo Requesting administrator rights...
  powershell -NoProfile -Command "Start-Process '%~f0' -Verb RunAs"
  exit /b
)
```

**Why `.cmd` and not `.ps1` for the entry point:** right-clicking a `.ps1`
offers *Run with PowerShell*, which uses the machine execution policy and
closes instantly. A `.cmd` wrapper controls both.

---

## Part 2 — Script header (`.ps1`)

```powershell
#Requires -Version 5.1
<#
  <Name>.ps1 — one-line purpose.
  Read-only: <yes/no>.  Admin: <required/not required>.
  Run with:  Run-<Name>.cmd   (or  powershell -NoProfile -ExecutionPolicy Bypass -File .\<Name>.ps1)
#>

[CmdletBinding()]
param(
    [switch]$NoSpinner,
    [string]$PlaceholderValue = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$ProgressPreference    = 'SilentlyContinue'   # kills the blue progress bar that freezes downloads

$script:ExitCode = 0
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$trans = Join-Path $env:TEMP "<Name>-<USERNAME>-$stamp.log"

try { Start-Transcript -Path $trans -Append -ErrorAction Stop } catch { $trans = $null }

try {
    # ---- placeholder guard: fail loudly, never act on a placeholder ----
    if ($PlaceholderValue -match '[<>]') {
        throw "Placeholder left in place: '$PlaceholderValue'. Supply a real value."
    }

    # ---- shell guard: catch failure #1 before it does damage ----
    if ($IsWindows -eq $false -and (Get-Command wsl -ErrorAction SilentlyContinue)) {
        Write-Warning 'This script targets Windows PowerShell, not WSL.'
    }

    # ---- work happens here ----
}
catch {
    Write-Host ''
    Write-Host 'FAILED' -ForegroundColor Red
    Write-Host ("  {0}" -f $_.Exception.Message) -ForegroundColor Red
    Write-Host ("  at {0}:{1}" -f $_.InvocationInfo.ScriptName, $_.InvocationInfo.ScriptLineNumber)
    $script:ExitCode = 1
}
finally {
    if ($trans) {
        Stop-Transcript | Out-Null
        Write-Host ''
        Write-Host ("Log: {0}" -f $trans) -ForegroundColor DarkGray
    }
    exit $script:ExitCode
}
```

Key points:

| Line | Prevents |
|------|----------|
| `Set-StrictMode` | Silent `$null` property access producing a wrong result |
| `$ErrorActionPreference = 'Stop'` | Non-terminating errors scrolling past while the script "succeeds" |
| `$ProgressPreference` | `Invoke-WebRequest` crawling at ~1% for minutes |
| placeholder guard | Mutating state with `<GUID>` still in the command |
| `Start-Transcript` | No evidence to share when it fails |
| `exit $script:ExitCode` | Caller (`%ERRORLEVEL%` / `$LASTEXITCODE`) seeing 0 on failure |

---

## Part 3 — Exit codes

Agree on these and document them. A reader running the wrapper sees the number
and knows what to do next without reading the script.

| Code | Meaning | Reader action |
|------|---------|---------------|
| `0` | Success | Continue |
| `1` | Generic failure | Read the red `FAILED` block, check the transcript |
| `2` | User cancelled | Re-run and complete the prompt |
| `3` | Prerequisite missing (policy, elevation, feature) | Follow the printed instruction |
| `4` | Bad arguments | Check for an unfilled placeholder |
| `5` | Not supported on this platform | Use the bash variant (Part 5) |

Native tools return their own codes and do **not** inherit this table. Always
capture and translate them:

```powershell
$rc = 0
try { & msiexec.exe /x $Guid /qb /norestart "/l*$log"; $rc = $LASTEXITCODE } catch { $rc = 1 }

switch ($rc) {
    0    { Write-Host 'Done.' }
    3010 { Write-Warning 'Succeeded — a reboot is required.'; $script:ExitCode = 0 }
    1605 { Write-Host 'Product is not installed.' }
    1618 { Write-Warning 'Another installation is in progress. Wait and retry.' }
    1619 { Write-Host 'Package could not be opened — path wrong or file missing.' }
    1633 { Write-Host 'Platform unsupported.' }
    default { Write-Host "Unhandled exit code $rc — see $log"; $script:ExitCode = 1 }
}
```

> The MSI codes above are the commonly documented `msiexec` return values.
> Treat them as reference, not a contract — **verify against your own log**
> before relying on a specific number. Third-party installers (winget
> packages, vendor `.exe`) pick their own meanings.

---

## Part 4 — Copy-paste rules for docs

Every command block in a guide must satisfy:

- [ ] Language fence is correct (`powershell` / `cmd` / `bash`)
- [ ] No line exceeds ~110 characters — wrapped lines get joined incorrectly
- [ ] No trailing backslash continuation (cmd and bash disagree on it)
- [ ] No `>>`-dependent multi-line input
- [ ] Paths use `$env:USERPROFILE`, `%USERPROFILE%`, or `$HOME` — never `C:\Users\<USERNAME>`
- [ ] Placeholders are in `<>` and the block either refuses to run or is read-only
- [ ] A read-only check comes **before** any mutating command
- [ ] Expected output is shown immediately after the command

The last one matters most for evidence. Format:

````markdown
```powershell
Get-CimInstance Win32_ComputerSystem | Select-Object HypervisorPresent
```

Expected:

```text
HypervisorPresent
-----------------
             True
```

If `False`, stop — enable virtualisation in firmware before continuing.
````

---

## Part 5 — Linux/WSL equivalent

PowerShell scripts do not run natively on Linux. Where a cross-platform step is
needed, provide both and label them.

| Task | PowerShell (Windows) | Bash (WSL2) |
|------|----------------------|-------------|
| Am I elevated? | `(Security.Principal.WindowsPrincipal[Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)` | `id -u` → `0` means root |
| Log this run | `Start-Transcript -Path $log` | `script -q "$log"` or `exec > >(tee -a "$log") 2>&1` |
| Fail on error | `$ErrorActionPreference = 'Stop'` | `set -euo pipefail` |
| Exit code | `exit $code` | `exit "$code"` |
| Pause | `pause` (in `.cmd`) | `read -rp 'Press Enter…'` |

**Bash click-to-run** — the `.desktop` equivalent is a shell script plus
`chmod +x`. Same two rules apply: resolve to the script's own directory, and
pause before exiting.

```bash
#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"     # failure #3 equivalent

run() { "$@" || { rc=$?; printf '\nFAILED (exit %s): %s\n' "$rc" "$*"; read -rp 'Enter to close…'; exit "$rc"; }; }

run ./verify-xrdp.sh
```

Write it with LF endings. A CRLF script fails with `bad interpreter: /bin/bash^M`.
From PowerShell, when writing a file that WSL will execute:

```powershell
($text -replace "`r`n", "`n") | Set-Content -NoNewline -Encoding utf8NoBOM "<Name>.sh"
```

---

## Part 6 — Anonymising evidence before sharing

Logs are the evidence this project depends on — and logs are full of
identifiers. Scrub them **before** pasting anywhere.

`scripts/anonymize.py` reads a log and writes sanitised text with the standard
placeholders. It never modifies the input.

```cmd
scripts\Anonymize.cmd run.log          REM writes run.log.safe, prints counts
scripts\Anonymize.cmd --show           REM print the active rules
```

Or directly, cross-platform:

```bash
python scripts/anonymize.py --report run.log > run.safe
```

### What it replaces

| Detected | Becomes | Source |
|----------|---------|--------|
| Windows/Linux account name | `<USERNAME>` | `$USERNAME`, `$USER`, `USERPROFILE`, `getpass` |
| Computer name (short, FQDN, lowercase) | `<HOSTNAME>` | `socket.gethostname()` |
| `C:\Users\…`, `/home/…`, `/Users/…` segments | `<USERNAME>` | path lookbehind rules |
| Email addresses | `<EMAIL>` | regex (on by default) |
| IPv4 addresses | `<IP>` | regex (on by default) |
| GUIDs | `<GUID>` | regex (on by default) |

Add anything machine-specific it cannot infer:

```bash
python scripts/anonymize.py --extra "<PROJECT_DIR>=<PROJECT_DIR>" run.log
```

> **Quote the `--extra` value.** `<` is a redirection operator in `cmd` and a
> reserved character in PowerShell. Unquoted, the shell eats it and you get
> *"The system cannot find the file specified"* rather than an error from the
> script.

### Verify, do not assume

Run `--show` and read the rules. If your account or hostname is not in the
list, it is **not** being scrubbed.

Two checks worth running every time:

```bash
# 1. nothing identifiable survives
python scripts/anonymize.py --report run.log > run.safe

# 2. the tool is idempotent - a second pass changes nothing
python scripts/anonymize.py run.safe > run.safe2
diff run.safe run.safe2 && echo idempotent
```

Fixture for regression testing: `scripts/samples/sample-prompt.log` with the
expected result in `scripts/samples/expected.safe.log`.

### Limits

- It matches **known strings**, so a username you never told it about survives.
  Read `--show` output before trusting a file.
- Redaction is not encryption. Do not paste raw secrets either — rotate them.
- Prompt lines render oddly: `C:\Users\jdoe>` becomes `C:\Users\<USERNAME>>`,
  because the placeholder's own `>` plus the prompt's `>`. Cosmetic, not a bug.

---

## Part 7 — Pre-publish checklist

Before any script or block goes into `docs/`:

1. Run it from a **clean** PowerShell (no profile, default directory).
2. Run it via the `.cmd` wrapper — confirm the window stays open and the exit
   code prints.
3. Run it with a placeholder still unfilled — confirm it **refuses**, not runs.
4. Run it twice — confirm the second run is idempotent or says so.
5. Confirm the transcript path prints and the file exists afterwards.
6. Copy one line out of the rendered docs and paste it — confirm it still works.
7. Run any captured log through `anonymize.py` and read `--show` before sharing.

Step 6 catches the majority of real-world breakage. Step 7 protects you when it
happens.

---

## Related

- [`powershell-vscode.md`](powershell-vscode.md) — editor setup
- [`linux-basics.md`](linux-basics.md) — shell differences
