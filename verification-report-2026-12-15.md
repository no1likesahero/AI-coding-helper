# Claim Verification Report — Docker/WSL Handoff

*Run: 2026-12-15, from the Toolwisz workspace (Windows host, isolated shell).
WSL itself was NOT accessible from the verification shell
(`wsl -l -v` → `Wsl/E_ACCESSDENIED`), so WSL-internal state could not be
checked live. Placeholders per handoff convention.*

---

## Verdict table

| # | Claim (from handoff) | Verdict | Evidence |
|---|----------------------|---------|----------|
| 1 | Leftover "Docker Sandboxes" MSI blocks Docker Desktop; fix = `msiexec /x {MSI_PRODUCT_CODE}` then winget install | **CONFIRMED (fact); fix UNRESOLVED — see Addendum** | Registry scans: `HKLM\...\Uninstall` (64-bit) → 0 Docker matches; `HKLM\...\WOW6432Node\...\Uninstall` → 0 matches; `HKCU` → access denied in isolated shell. Disk: no `C:\Program Files\Docker`, no `%LOCALAPPDATA%\Docker Desktop`, no `Docker*.msi` in `%TEMP%`. The real `{MSI_PRODUCT_CODE}` was never supplied. The winget **package id is valid**: `Docker/DockerDesktop` manifest exists in microsoft/winget-pkgs. |
| 2 | Docker Desktop is closed-source (cannot be built); Engine (`docker/docker`) is open and buildable via `buildx bake binary-smoketest` / `bake dind` | **VERIFIED** | Desktop is proprietary under the Docker Subscription Service Agreement (docs.docker.com/subscription-billing/desktop-license). Engine/Moby is Apache 2.0 (github.com/moby/moby LICENSE). Bake targets confirmed in a fresh shallow clone of moby/moby master: `docker-bake.hcl:117 target "binary-smoketest"` (used by `.github/workflows/test.yml:247`, documented in `Dockerfile:679`), and `docker-bake.hcl:184 target "dind"`. |
| 3 | WSLg supports single GUI apps only; full desktop requires xrdp | **VERIFIED (with wording caveat)** | Microsoft Learn (learn.microsoft.com/windows/wsl/tutorials/gui-apps): "Support for GUI apps on WSL does not provide a full desktop experience. It relies on Windows desktop…". Caveat: xrdp is the common full-desktop workaround, not the only one (VNC servers, third-party X servers exist) — "requires" is slightly strong. |
| 4 | Prior xrdp black screen: `~/.xsession` referenced `startplasma-x11` (not installed) → exit 127; fix = `xfce4-session` + xfce4 packages | **PLAUSIBLE — not live-verifiable here** | WSL inaccessible from the verification shell. Mechanism is consistent with POSIX: 127 = "command not found", and xrdp-sesman terminates the session when `~/.xsession` fails. The handoff's diagnostic commands (`tail ~/.xsession-errors`, `sudo tail /var/log/xrdp-sesman.log`, `ss -tlnp \| grep 3390`) are sound. Verify live in WSL. |
| 5 | Stale Docker 18.09 (18.09.8/18.09.7 skew) purged; modern Docker CE from Docker's apt repo | **NOT VERIFIABLE HERE** | Requires WSL access. Check in WSL: `docker version` (client/server should both be 29.x and match) and `dpkg -l \| grep -i docker` (expect `docker-ce`, no `docker.io`). |
| 6a | `/^hack/` is a sed/awk regex address meaning "lines starting with `hack`" | **VERIFIED (semantics)** | Standard POSIX sed/awk address syntax; demonstrated: `sed -n '/^hack/p'` ≡ regex `^hack` matching line-initial `hack` only. |
| 6b | Literal string `/^hack/` not found in moby/moby; likely a gitignore/regex mix-up | **FALSIFIED — found, and it is neither sed nor gitignore** | `git grep -n -F '/^hack/' HEAD` on a fresh moby/moby clone (master, 2026-12-15) returns exactly one hit: **`.github/renovate.json5:25`** — `"managerFilePatterns": ["/^hack/make\\.ps1$/"]`. That is a **Renovate** config regex (Renovate patterns are slash-delimited regexes) matching the file path `hack/make.ps1` — moby's PowerShell build script. So the string's true origin is Renovate dependency-bot config, not a sed/awk address or a gitignore mix-up. Caveat: verified on master HEAD, not on the user's `docker-v29.10.2` tag. |
| 7 | Source clone is tag `docker-v29.10.2`, commit `d47b4722` | **VERIFIED (upstream)** | `git ls-remote https://github.com/docker/docker refs/tags/docker-v29.10.2*` → tag object `520056c4…`, peeled commit **`d47b4722349508a1cdad9fe684a649feedec33de`** — matches `d47b4722`. Docker Engine 29.10.2 is a real release (2026-12-10, docs.docker.com/engine/release-notes/29). |

---

## Addendum — Claim 1 confirmed (2026-12-15, later same day)

User screenshot: Docker Desktop installer **4.10.2 (247973)** aborts with
*"MSI installation detected — You need to uninstall the Docker Desktop MSI
in order to install Docker Desktop with this installer."* This upgrades
Claim 1 from UNVERIFIABLE to **CONFIRMED**: a previous MSI-based Docker
Desktop registration exists and blocks the new installer.

> **Issue status: UNRESOLVED** (marked at user request, 2026-12-15).
> The blocker is confirmed but **not yet removed** — the uninstall has not
> succeeded (last attempt: `msiexec` exit code 4 = command-line syntax
> error, nothing uninstalled).
> **Next step:** run `Find-DockerMsi.ps1` from an elevated PowerShell to
> get the `{ProductCode}`, then `Uninstall-And-Install-Docker.ps1
> -ProductCode '{GUID}'` (or quoted `msiexec.exe /x '{GUID}' /qb`),
> then `winget install -e --id Docker.DockerDesktop`.

Corrections to the original verdict:

- The earlier "no traces found" registry/disk scans ran in the **isolated
  agent shell**, whose registry view proved unreliable (HKCU was
  access-denied; HKLM showed 0 Docker entries despite the blocker existing).
  Do not trust isolated-shell registry scans for this check — re-run
  `Find-DockerMsi.ps1` from an elevated, non-isolated PowerShell.
- The handoff named the blocker a "Docker Sandboxes" MSI; the installer
  names it a **Docker Desktop** MSI. The find script will print the actual
  `DisplayName` and `ProductCode` GUID.
- Installer version note: 4.10.2 is a late-2022-era build. If that is an
  old saved installer, prefer the current one via
  `winget install -e --id Docker.DockerDesktop` after the MSI is removed —
  the uninstall step is identical either way.

Deliverables recreated in the workspace (were listed in the handoff but
absent here): `Find-DockerMsi.ps1`, `Uninstall-And-Install-Docker.ps1`.

## Notable finding (the `/^hack/` story, corrected)

The handoff's explanation was close but wrong in an interesting way:

- `/^hack/` **does** exist in moby/moby — once, in `.github/renovate.json5`.
- It is **not** a sed/awk address there. Renovate's `managerFilePatterns`
  are regexes wrapped in slashes; `/^hack/make\.ps1$/` means "the file
  `hack/make.ps1`" — the repo's PowerShell build entry point.
- Practical implication: if this string surfaced during a Renovate/Dependabot
  PR or a config review, it is dependency-bot file-matching syntax. If it
  surfaced from a script, it would be sed/awk address syntax — same spelling,
  different tool. Context decides which.

## Recommended follow-ups (things this shell could not check)

1. In WSL: `docker version`, `dpkg -l | grep -i docker`, `cat ~/.xsession`,
   `ss -tlnp | grep 3390`, `systemctl status xrdp` — closes claims 4 & 5.
2. On Windows (non-isolated shell, elevated): re-run the registry scan for
   `Docker` under `HKCU` and `HKLM\SOFTWARE\Classes\Installer\Products` to
   settle claim 1 one way or the other.
3. If desired: repeat the `/^hack/` grep at tag `docker-v29.10.2` exactly
   (the verification used master HEAD), and grep sibling repos
   (docker/cli, buildx, compose) per handoff open item 4.

## Artifacts

- Fresh shallow clone used for verification: `moby-verify/` in the workspace
  (checkout partially failed on Windows long-path testdata filenames; the
  object database is complete, which is all `git grep HEAD` needs).
  Delete when no longer needed.
