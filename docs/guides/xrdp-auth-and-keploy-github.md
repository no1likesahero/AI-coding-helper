# xrdp Login Fix + Keploy/GitHub Setup

_Generated 2026-12-15. Placeholders: `<LINUX_USER>` = your WSL Ubuntu username
(run `whoami` inside Ubuntu to confirm), `<HOSTNAME>` = your machine name._

## Goal

1. Log in to the local WSL Linux desktop over Remote Desktop without
   authentication errors.
2. Sign in to Keploy with a GitHub account and verify it works.

## Constraints

- Remote Desktop target is `localhost:3390` (xrdp inside WSL listens there;
  Windows' own RDP on 3389 stays off).
- xrdp authenticates against the **WSL Linux account**, never the Windows
  account. Do not delete/recreate the distro to fix a password problem —
  reset the password instead.
- The Keploy CLI is Linux-native: run its commands **inside Ubuntu/WSL**.
- `keploy login` needs a browser approval step: use the Windows browser.

## Expected output

- Part 1: mstsc connects to `localhost:3390` and the XFCE desktop loads.
- Part 2: `keploy login` reports a signed-in session; `keploy mock status`
  runs without auth errors.

---

## Part 1 — Fix xrdp authentication

### Step 1: Confirm the Linux username

Inside Ubuntu:

```bash
whoami
```

### Step 2: Reset the password

From PowerShell (preferred — works even if you can't log in anywhere else):

```powershell
wsl -d Ubuntu -u root passwd <LINUX_USER>
```

Or inside Ubuntu:

```bash
passwd
```

Note: typed characters do not echo while typing a Unix password — that is
normal, not a broken terminal.

### Step 3: Connect

Open Remote Desktop (`mstsc`) and enter:

| Field | Value |
|---|---|
| Computer | `localhost:3390` |
| Username | exact output of `whoami` (lowercase, no `<HOSTNAME>\` prefix) |
| Domain | leave blank |
| Password | the one set in Step 2 |

### Step 4: If it still fails

Inspect the xrdp session log inside Ubuntu:

```bash
sudo tail -n 50 /var/log/xrdp-sesman.log
```

Common findings:

| Log/session symptom | Cause | Fix |
|---|---|---|
| `login failed for user <LINUX_USER>` | wrong username/password | re-run Step 2; re-check `whoami` spelling |
| authenticates, then black screen | session file missing | confirm `~/.xsession` contains `xfce4-session`; remove `~/.xsessionrc` |
| connection refused (mstsc 0x204) | nothing listening | `systemctl status xrdp`; if inactive: `sudo systemctl enable --now xrdp` |

### Step 5: Clean reinstall (escalation ladder)

Only climb **one tier at a time**, and re-test with mstsc after each. Most
login failures are fixed at Tier 0 or 1; jumping straight to Tier 3 destroys
work for no reason.

| Tier | Destroys | Use when |
|------|----------|----------|
| 0 | nothing | services look right but a session is stuck |
| 1 | your session config only | black screen, or XFCE starts then dies |
| 2 | xrdp + XFCE packages | auth works, session never launches |
| 3 | **the entire Linux install** | nothing above works, or the distro is corrupt |

Before any tier: capture evidence so the failure is reproducible.

```bash
sudo tail -n 50 /var/log/xrdp-sesman.log  > /tmp/xrdp-before.log 2>&1
tail -n 50 ~/.xsession-errors             > /tmp/xsession-before.log 2>&1
```

#### Tier 0 — restart the services

```bash
sudo systemctl restart xrdp xrdp-sesman
systemctl is-active xrdp xrdp-sesman
```

Expected: `active` twice.

#### Tier 1 — reset session config

Stale X locks and a stray `~/.xsessionrc` are the usual cause of "authenticates,
then black screen".

```bash
rm -f ~/.xsessionrc ~/.Xauthority ~/.ICEauthority
echo xfce4-session > ~/.xsession
rm -f /tmp/.X11-unix/X* 2>/dev/null
sudo systemctl restart xrdp xrdp-sesman
```

Re-test with mstsc before going further.

#### Tier 2 — purge and reinstall xrdp + XFCE

```bash
sudo apt purge -y xrdp xrdp-sesman xfce4 xfce4-goodies
sudo apt autoremove -y
sudo rm -f /etc/xrdp/xrdp.ini /etc/xrdp/sesman.ini   # drop edited configs too
sudo apt install -y xrdp xfce4 xfce4-goodies
sudo adduser xrdp ssl-cert
sudo systemctl enable --now xrdp
```

Then re-apply the two settings this project depends on:

```bash
echo xfce4-session > ~/.xsession
sudo sed -i 's/^port=.*/port=3390/' /etc/xrdp/xrdp.ini
sudo systemctl restart xrdp xrdp-sesman
ss -tln | grep 3390
```

Expected: one `LISTEN` line on `3390`.

#### Tier 3 — rebuild the distro (**destructive**)

> ⚠️ This deletes **every file inside Ubuntu** — source trees, `~/src/docker`,
> cloned repos, package state. Back up first, and confirm you actually need it:
> Tiers 0–2 fix the large majority of xrdp failures.

Back up from PowerShell:

```powershell
wsl --shutdown
wsl --export Ubuntu "$env:USERPROFILE\ubuntu-backup-$(Get-Date -Format yyyyMMdd).tar"
```

Confirm the archive is non-trivial before deleting anything:

```powershell
Get-Item "$env:USERPROFILE\ubuntu-backup-*.tar" | Select-Object Name, Length
```

Rebuild:

```powershell
wsl --unregister Ubuntu
wsl --install -d Ubuntu
```

Or restore the backup instead of starting clean:

```powershell
wsl --unregister Ubuntu
wsl --import Ubuntu "$env:USERPROFILE\WSL\Ubuntu" "$env:USERPROFILE\ubuntu-backup-<DATE>.tar" --version 2
```

After a rebuild, `/etc/wsl.conf`, systemd, xrdp, XFCE and Docker all have to be
reinstalled from scratch — treat it as a fresh machine.

**Do not rebuild the distro to fix a password problem.** Reset the password
(Step 2) instead; a rebuild cannot recover data you have not exported.

---

## Part 2 — Keploy + GitHub setup

### Step 1: Install the CLI (skip if `keploy version` already works)

Inside Ubuntu:

```bash
curl -sS --fail -L https://keploy.io/install.sh | bash
```

### Step 2: Sign in with GitHub

```bash
keploy login
```

- A browser window opens to app.keploy.io — choose **Sign in with GitHub**.
- Approve the sign-in code; the command waits and then reports success.
- Alternative (no browser on the machine running the CLI):

```bash
keploy login --no-wait
# open the printed link in any browser and approve, then:
keploy login --finish
```

### Step 3: Verify

```bash
keploy mock status
```

Expected: mock service status prints without an authentication error.

### Step 4 (optional): Wire into GitHub Copilot in VS Code

```bash
keploy mcp-install --editor github-copilot
```

Copilot has no on-disk config file, so the command prints a block — paste it
into your MCP configuration as instructed. Tokens expire after 90 days;
refresh with `keploy mcp-install --rotate`.

### Not covered here

GitHub Actions CI integration (`keploy.yml` + workflow in a repo) is a
separate setup — see https://keploy.io/docs/ci-cd/github/

---

## Automated validation (script)

Two files run the whole check for you — **read-only by default**:

| File | Purpose |
|---|---|
| `Run-Validate-WslDesktop.cmd` | Double-click entry point (click-to-run wrapper) |
| `Validate-WslDesktop.ps1` | The checks; pass `-Fix` to let it start xrdp if inactive |

What it validates, in order:

1. `wsl.exe` present → 2. distro registered → 3. distro boots & runs commands
→ 4. `~/.xsession` is `xfce4-session` → 5. xrdp service active
→ 6. port 3390 listening inside WSL → 7. port 3390 reachable from Windows
→ 8. Keploy CLI installed → 9. Keploy signed in (`keploy login --show`)

Exit codes: `0` all pass · `1` check(s) failed (hints printed per FAIL)
· `3` prerequisite missing (WSL/Ubuntu) · `4` bad arguments/placeholder.
A transcript log is written to `%TEMP%` on every run.

Usage:

```cmd
Run-Validate-WslDesktop.cmd          REM validate only
Run-Validate-WslDesktop.cmd -Fix     REM validate + start xrdp if stopped
```

> ⏳ **Pending verification:** not yet run on a live machine (assistant sandbox
> blocks `wsl`/PowerShell) —
> treat the first run as checklist step 1 of
> [powershell-fault-tolerance.md](powershell-fault-tolerance.md) Part 7 and
> paste the summary output back for review.

---

## Safety notes

- Never port-forward 3390/3389 to the internet; use a VPN (e.g. Tailscale)
  for off-machine access.
- The VS Code extension must be published by exactly `keploy.keployio`;
  lookalikes ("Keyploy", other publishers) are typosquat risk — uninstall on
  sight.
- `keploy mock status` is a read-only diagnostic; safe to run any time.
