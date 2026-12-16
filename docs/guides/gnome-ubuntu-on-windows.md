# Ubuntu + GNOME on Windows — From a Missing Docker MSI to a Working Linux Desktop

**Goal:** show how a working Ubuntu/GNOME-on-Windows setup is actually reached,
told in the order events happened on `<HOSTNAME>` — starting with a Docker
Desktop install blocked by a leftover MSI, and ending with a full Linux desktop
reachable over RDP. Use it as both a reproducible recipe and a playbook for the
next machine that misbehaves.

_Run commands in **PowerShell** (Windows) or the **Ubuntu** WSL shell as
noted. Placeholders: `<USERNAME>` = WSL/Unix user, `<HOSTNAME>` = Windows host,
`<MSI_PRODUCT_CODE>` = product code of the blocking installer._

---

## The order of events

### 1. Docker Desktop refused to install — a ghost MSI was in the way

The Docker Desktop installer failed because a leftover **"Docker Sandboxes"**
MSI from an old install was still registered on the system and blocked the new
one.

- **Find the blocker** — `Find-DockerMsi.ps1` scans for Docker-related MSI
  products and files that can wedge an install.
- **Remove it** — `msiexec /x <MSI_PRODUCT_CODE>` uninstalls the leftover.
- **Reinstall** — `winget install -e --id Docker.DockerDesktop`.

`Uninstall-And-Install-Docker.ps1` does all three steps in order: uninstall the
blocking MSI → clean leftovers → silent-install Docker Desktop. Afterwards,
enable **Settings → Resources → WSL → Integration** for the Ubuntu distro.

> Lesson: a failed installer on Windows is often not about the installer.
> Check for orphaned MSIs before retrying anything.

### 2. Docker inside WSL was a decade out of date

The WSL Ubuntu side carried a stale **Docker 18.09** (client/server skew
18.09.8/18.09.7 — a classic sign of half-upgraded packages). Fix:

```bash
# clean-docker-ubuntu.sh — purge stale docker.io, clean artifacts,
# then install modern Docker CE from Docker's official apt repo
sudo docker run --rm hello-world   # verify: "Hello from Docker!"
```

> Lesson: distro-packaged `docker.io` and Docker's own apt repo coexist badly.
> Purge first, then add the official repo.

### 3. Ubuntu itself — WSL2 + GNOME via WSLg

```powershell
wsl --install -d Ubuntu
wsl -l -v        # expect: Ubuntu   Running/Stopped   2
```

Ubuntu ships the GNOME ecosystem, and Windows 11's **WSLg** runs any X11 or
Wayland app as a normal Windows window — no X server, no RDP:

```bash
sudo apt update && sudo apt install -y x11-apps
clock &          # test: xclock appears as a Linux window on the Windows desktop
```

WSLg's limit: **single apps only**. It has no concept of a full desktop.

### 4. A full desktop needs xrdp — and a black screen taught why

A full desktop session is hosted inside WSL with **xrdp**. The first attempt
showed a black screen: `~/.xsession` referenced `startplasma-x11`, which was
never installed → the session exited with code **127**.

```bash
sudo apt install -y xfce4 xfce4-goodies xrdp
echo xfce4-session > ~/.xsession     # must name an INSTALLED session
sudo adduser xrdp ssl-cert
```

> Lesson: `~/.xsession` is a promise. If the binary isn't installed, the
> session dies instantly — and xrdp shows you nothing but black.

### 5. Port 3389 belonged to Windows — xrdp moved to 3390

Windows RDP already listens on **3389**, so xrdp was reconfigured to port
**3390**. Connect with:

- `mstsc` → `localhost:3390`, session type **Xorg**
- username: plain `<USERNAME>` — **no `<HOSTNAME>\` prefix**. Windows often
  saves RDP credentials with the domain prefix; xrdp rejects them.

### 6. systemd and the finishing touches

systemd was enabled in WSL via `/etc/wsl.conf` (so services like xrdp start
with the distro), and Docker Desktop's WSL integration was switched on for
Ubuntu — so the Windows-side Docker CLI and the WSL-side dockerd finally speak
to each other.

**Current state of `<HOSTNAME>`:** ⏳ **Pending verification** — the summary
below is taken from the prior session's handoff notes and has not been
re-tested on `<HOSTNAME>`: WSL2 Ubuntu installed · GNOME/WSLg apps
work · xrdp serves XFCE on port **3390** · Docker CE verified with
`hello-world` · systemd enabled.

---

## Verify / diagnose

```bash
ss -tlnp | grep 3390                 # xrdp listening?
tail ~/.xsession-errors              # what the session tried to run
sudo tail /var/log/xrdp-sesman.log   # session manager's view of logins
wsl -l -v                            # distro running under WSL 2?
```

## Takeaways

1. **Orphaned installers block new ones** — find and remove leftover MSIs
   before reinstalling anything.
2. **Two Dockers is zero Dockers** — purge stale distro packages, then use
   Docker's official apt repo.
3. **WSLg = single apps, xrdp = full desktop.** Know which one you need.
4. **`~/.xsession` must reference an installed session** — or get a black
   screen and exit 127.
5. **3389 is taken** — put xrdp on 3390 and connect to `localhost:3390`.
6. **Log in as plain `<USERNAME>`** — any `<HOSTNAME>\` prefix breaks xrdp.

## Related guides

- [WSL Ubuntu Setup Guide](../../wsl-ubuntu-setup-guide.md) — the step-by-step install version of all this
- [xrdp Login Fix + Keploy/GitHub Setup](xrdp-auth-and-keploy-github.md) — when RDP auth itself fails
- [How Linux Works — and How It Differs from Windows](linux-basics.md)
- [How Hidden Folders Work](hidden-folders.md) — the hidden `.git` folder every WSL project grows
