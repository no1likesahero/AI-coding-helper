# WSL Ubuntu Setup Guide: Terminal, GUI Apps, and Remote Desktop

_Generated 2026-12-15. Replace <USERNAME> with your actual account name. Run commands in **PowerShell** (Windows) or inside the **Ubuntu** WSL shell as noted._

> **⏳ Pending verification — note for this machine (per session log,
> not re-run this session):** Parts 1–3.3 are **already done**
> — WSL2 Ubuntu is installed, GNOME/WSLg works, and xrdp is active on port
> **3390**. The only step that applies is **3.4**: connect with Remote Desktop
> to `localhost:3390` (not 8080) and log in with the **Linux** username/password.

**Related guides:**

- [xrdp Login Fix + Keploy/GitHub Setup](docs/guides/xrdp-auth-and-keploy-github.md) — fixing RDP authentication failures (password reset, `xrdp-sesman.log` diagnosis) and Keploy sign-in via GitHub
- [How Linux Works — and How It Differs from Windows](docs/guides/linux-basics.md)

## Part 1 — Install WSL + Ubuntu (terminal / dev environment)

In PowerShell:

```powershell
wsl --install -d Ubuntu
```

- Reboot if prompted, then Ubuntu opens and asks you to create a Linux username/password (this is separate from your Windows account — pick something you'll remember; it's the login you'll use for RDP later).
- Verify:

```powershell
wsl -l -v
```

Expected: `Ubuntu   Running/Stopped   2`

Dev usage:
- Run `wsl` (or start "Ubuntu" from the Start menu) for a Linux shell.
- VS Code: install the **WSL** extension, then Command Palette → "WSL: Connect to WSL". Your projects work best under the Linux home (`~`), not `/mnt/c/...`.

## Part 2 — Linux GUI apps (WSLg, no setup needed)

Windows 11 (build 22000+) includes WSLg, so GUI apps just work:

```bash
sudo apt update && sudo apt install -y x11-apps
clock &   # test: run `xclock` — a Linux window should appear on your Windows desktop
```

Any X11/Wayland app (`gedit`, `firefox`, `xfce4-taskmanager`, ...) opens as a normal window. No RDP involved.

## Part 3 — Full Linux desktop via xrdp (remote access)

### 3.1 Install the desktop + xrdp (inside Ubuntu)

```bash
sudo apt update
sudo apt install -y xfce4 xfce4-goodies xrdp
echo xfce4-session > ~/.xsession
sudo adduser xrdp ssl-cert
```

### 3.2 Move xrdp off port 3389 (avoids clashing with Windows RDP)

```bash
sudo sed -i 's/port=3389/port=3390/' /etc/xrdp/xrdp.ini
```

(This is why guides sometimes say to connect to a nonstandard port like `localhost:3390` — not 8080.)

### 3.3 Enable systemd so xrdp starts automatically

```bash
sudo tee -a /etc/wsl.conf <<'EOF'
[boot]
systemd=true
EOF
```

Then from PowerShell:

```powershell
wsl --shutdown
```

Reopen Ubuntu and start the service:

```bash
sudo systemctl enable --now xrdp
systemctl status xrdp   # should be active (running)
```

### 3.4 Connect

**From this same PC** — open Remote Desktop (mstsc) and connect to:

```
localhost:3390
```

Log in with the **Linux username/password** you created in Part 1 (not your Windows account).

**From another device** — do NOT port-forward RDP through your router to the internet. Instead:

1. Install **Tailscale** (free) on both machines.
2. Connect to the Ubuntu machine's Tailscale IP on port 3390, e.g. `100.x.y.z:3390`.

If you must use the LAN only: connect to the PC's LAN IP with mirrored networking, or set up a `netsh interface portproxy` from Windows to WSL. Ask before going this route — there are a couple of Windows-version-dependent wrinkles.

## Security notes

- Never expose port 3389/3390 to the internet; use Tailscale/VPN.
- Use a strong Linux password — xrdp credentials protect a full shell.
- Windows' own RDP hosting (port 3389) can stay **off**; you don't need it for any of this.
- `wsl --shutdown` stops everything, including the xrdp desktop.

## Troubleshooting quick reference

| Symptom | Fix |
|---|---|
| mstsc error 0x204 | Nothing listening on that host:port — check `systemctl status xrdp`, correct port, and that you're on `localhost:3390` |
| Black screen after login | Wrong session file — confirm `~/.xsession` contains `xfce4-session`; delete `~/.xsessionrc` if present |
| GUI apps fail after Windows update | `wsl --update` in PowerShell, then `wsl --shutdown` |
| "The requested operation requires elevation" | Re-run PowerShell as Administrator |
