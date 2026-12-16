# How Linux Works — and How It Differs from Windows

A practical explainer for developers coming from Windows, written for this
repo's audience: people who want to understand their environment well enough
to code safely and isolate untrusted things.

---

## 1. What "Linux" actually is

**Linux is a kernel** — the core of the operating system that manages
processes, memory, devices, and files. What people install as "Linux" is a
**distribution** (distro): the kernel plus a package system, utilities, and
often a desktop environment.

| Layer | Example pieces | Windows equivalent |
|-------|----------------|--------------------|
| Kernel | `linux` (Linus Torvalds et al.) | Windows NT kernel (`ntoskrnl`) |
| Distro packaging | Ubuntu/Debian (`apt`), Fedora (`dnf`), Arch (`pacman`) | Windows Update / winget |
| Desktop | GNOME, KDE (optional!) | Explorer shell (mandatory) |
| Userland tools | GNU coreutils, systemd | System32, services.exe |

Key consequence: **the same commands work across distros**, because you're
talking to the same kernel. Learning Linux is mostly learning one system,
not six.

## 2. Core mental models

### Everything is a file
Devices, processes, and kernel settings are all files:

- `/dev/sda` — a disk
- `/proc/1234/` — running process 1234, as readable files
- `/sys/` — kernel devices and settings

This is why you can `grep`, pipe, and script almost everything. Windows
exposes similar ideas via WMI/registry, but with different tools.

### One process tree, no two trees
Windows has a Services console *and* a Task Manager *and* legacy control
panels — three lineages of the same idea. Linux converged on **systemd**:
services, mounts, timers, and sockets are all declared in unit files and
managed by `systemctl`:

```bash
systemctl status nginx      # like Services.msc, but scriptable
journalctl -u nginx -f      # like Event Viewer, streamable
```

### Users, groups, and permissions — the big difference
Windows assumes the logged-in user is an administrator for their own machine.
Linux assumes **every user is unprivileged by default**, and power is
temporarily borrowed:

- Files have an owner, a group, and three permission sets:
  `rwx` for owner / group / everyone-else (`-rw-r--r--` = 644).
- **Root** (uid 0) is the all-powerful account; you become it via `sudo`
  *per command*, not by being logged in as it.
- Secrets should be `chmod 600` (owner read/write only) — see §6.

This default-deny model is the single biggest cultural difference from
Windows, and the foundation of safe isolation (§5).

## 3. The file system

No drive letters. One tree rooted at `/`, with other disks **mounted** into it:

| Path | Purpose |
|------|---------|
| `/etc` | System configuration — **plain text files**, no registry |
| `/home/<USERNAME>` | Your files |
| `/usr` | Installed programs and libraries |
| `/var` | Logs, spools, variable data |
| `/tmp` | Scratch space (wiped on reboot on many distros) |
| `/proc`, `/sys` | Kernel/process information as files |

Two gotchas for Windows developers:

1. **Case sensitivity** — `README.md` and `readme.md` are *different files*.
   Code that works on Windows can break on Linux for this alone.
2. **Paths** — `/home/<USERNAME>/project` not `C:\Users\<USERNAME>\project`; tools that
   hardcode backslashes will misbehave. (Python's `pathlib` handles both.)

Configuration as plain text is a feature, not a limitation: it diffs, it
versions in git, and it scripts. This is why servers are usually Linux.

## 4. Packages and updates

| Aspect | Linux | Windows |
|--------|-------|---------|
| Install | Package manager + signed distro repo (`sudo apt install X`) | Per-app installers, Microsoft Store, winget |
| Trust model | Distro signs its repository; you trust the distro | You trust each vendor's installer |
| Updates | One command updates *everything* (`sudo apt upgrade`) | Per-app or Windows Update |
| System changes | Root-owned paths; `sudo` required | UAC prompts, admin accounts |

The repo-backed model means you rarely download random installers from the
web — a meaningful security difference, and one worth internalizing.

## 5. Isolation mechanisms (why this repo cares)

Linux gives you layers of isolation, cheapest first:

| Mechanism | What it isolates | Analogy |
|-----------|------------------|---------|
| **Unix users/groups + `chmod`** | File access between accounts | NTFS ACLs |
| **`sudo` rules** | Which commands a user may run as root | UAC, but per-command |
| **`unshare` / namespaces** | What a process can *see* (PIDs, network, mounts) | Job objects, on steroids |
| **`firejail` / `bubblewrap`** | Sandboxes whole apps with policy files | Windows Sandbox (app-level) |
| **Docker / Podman / LXC** | Full user-space via kernel namespaces + cgroups | Containers / Hyper-V isolation |
| **SELinux / AppArmor** | Mandatory access control *on top of* file permissions | AppLocker + WDAC |

Practical ladder for running untrusted code:

1. Run as a **non-root user** (you already should).
2. **Container** it (Docker/Podman) — note: default Docker is *not* a
   security boundary; rootless Podman or gVisor/Kata are stronger.
3. Add **seccomp/AppArmor** profiles for syscall and file policy.
4. For hostile code, a **VM** — namespaces share the kernel, and kernel bugs
   are the escape hatch.

Windows Sandbox and Hyper-V isolation solve a similar problem, but Linux's
advantage is that every layer is scriptable and auditable from text config —
which is exactly what "isolation as code" means for this repo.

## 6. Safe coding habits specific to Linux

- **Secrets**: `chmod 600 .env` and keep it out of git. (Pair with
  [Varlock](https://github.com/dmno-dev/varlock) for schema-validated,
  agent-safe env files.)
- **Never `sudo` casually**: if a command works without it, don't prepend it.
  `sudo rm -rf` is the classic catastrophic typo — no recycle bin, no warning.
- **Shell quoting = injection surface**: user input inside double quotes is
  evaluated. Prefer arrays (`"${args[@]}"`), or avoid shells entirely and use
  `exec`-style APIs. This is the #1 source of command-injection bugs.
- **`/tmp` is shared**: use `mktemp` for unique, correctly-permissioned temp
  files — never hardcoded `/tmp/myfile`.
- **Check exit codes**: `set -euo pipefail` in scripts; Linux tools fail
  silently in pipelines more often than Windows tools do.

## 7. Differences at a glance

| | Windows | Linux |
|---|---------|-------|
| Default privilege | Admin-ish user | Unprivileged user + `sudo` |
| Config | Registry, GUI panels | Plain text in `/etc` |
| Paths | `C:\Users\...`, case-insensitive | `/home/...`, case-sensitive |
| Package trust | Per-vendor installers | Signed distro repositories |
| Services | services.exe | systemd |
| Isolation | UAC, Windows Sandbox, Hyper-V | Permissions, namespaces, containers, SELinux/AppArmor |
| Scripting | PowerShell | Bash/sh + anything installed |
| Updates | Windows Update | Package manager, all apps at once |

## 8. Getting hands-on safely

You don't need to wipe a machine to learn:

- **WSL2** (Windows Subsystem for Linux) — a real Linux kernel on Windows;
  fine for learning, but note its filesystem bridge has different
  permission/performance semantics.
- **A VM** (VirtualBox/Hyper-V) — closer to "real," and itself an isolation
  exercise.
- **A container** (`docker run -it ubuntu bash`) — zero commitment, ideal for
  trying the §5 ladder.

Suggested first exercises: create a non-root user and a `chmod 600` secrets
file; install a package and watch *where* files land (`dpkg -L`); run an
unfamiliar script inside a container first; break a config file, then fix it
with `git diff` — because you keep `/etc` samples in version control.

---

*Sources checked 2026-12-15: Linux man-pages (`man 7 unix`, `man 2 unshare`),
distro documentation for Ubuntu/Fedora/Arch. Distro specifics vary; kernel
concepts do not.*
