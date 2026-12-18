# Session Log — 2026-12-15

> Placeholder convention (per handoff): `<HOSTNAME>`, `<USERNAME>`,
> `<SRC_DIR>` (default `~/src/docker/docker`), `<BUNDLE_DIR>` (default
> `~/src/docker/bundles`). No real identifiers are recorded in this log.

## Environment (as stated in handoff; not re-verified this session)

- Host: Windows 11, `<HOSTNAME>`, user `<USERNAME>`
- WSL2 Ubuntu; GNOME via WSLg; xrdp on port 3390; systemd via `/etc/wsl.conf`
- Docker Engine source: `<SRC_DIR>` @ tag `docker-v29.10.2`, commit `d47b4722`
- Verification shell: isolated Windows shell — **WSL access denied**
  (`wsl -l -v` → `Wsl/E_ACCESSDENIED`); `winget` not on PATH in that shell

## Actions taken

### 1. Claim verification (see `verification-report-2026-12-15.md`)

| Command / check | Result |
|-----------------|--------|
| `wsl -l -v` | E_ACCESSDENIED — WSL internals not checkable |
| `reg query HKLM\...\Uninstall /s /f "Docker"` | 0 matches |
| `reg query HKLM\...\WOW6432Node\...\Uninstall /s /f "Docker"` | 0 matches |
| `reg query HKCU\...\Uninstall /s /f "Docker"` | Access denied (isolated shell) |
| Disk scan: Program Files / LocalAppData / TEMP for Docker artifacts | None found |
| `git ls-remote docker/docker refs/tags/docker-v29.10.2*` | Tag exists; peeled commit `d47b4722349508a1cdad9fe684a649feedec33de` — matches handoff `d47b4722` |
| `git clone --depth 1 https://github.com/moby/moby moby-verify` | Objects complete; checkout partial (Windows long-path testdata) — clone **kept** per user |
| `git -C moby-verify grep -n -F "/^hack/" HEAD` | 1 hit: `.github/renovate.json5:25` (Renovate `managerFilePatterns` regex matching `hack/make.ps1`) — **falsifies** handoff claim 6b |
| `git -C moby-verify grep -n -F "binary-smoketest" HEAD` | Found: `docker-bake.hcl:117`, `test.yml:247`, `Dockerfile:679` — claim 2 verified |
| `git show HEAD:docker-bake.hcl` target list | `dind` target at line 184 — claim 2 verified |
| Web: WSLg full-desktop limitation | Verified (Microsoft Learn) |
| Web: Docker Desktop license / Moby license | Verified (proprietary DSSA / Apache 2.0) |
| Web: Docker Engine 29.10.2 release | Verified (2026-12-10) |
| Web: `Docker.DockerDesktop` winget manifest | Verified (microsoft/winget-pkgs) |
| Python demo: sed `/^hack/` address semantics | Verified |

### 2. File operations

- `verification-report.md` → copied to `verification-report-2026-12-15.md`
  (byte-identical, asserted) → original deleted, per user request.
- **All files kept**, including `moby-verify/` clone (user: "keep all the
  files i need a log").

### 3. Placeholder audit

- Scanned 8 workspace docs for real identifiers (hostname pattern,
  `C:\Users\<name>`, `/home/<name>`, emails).
- 4 raw hits → all resolved as false positives or generic prose:
  - `verification-report-2026-12-15.md`: URL slug `desktop-license`
  - `docs/guides/linux-basics.md`: generic "you" in example paths
- Normalized `linux-basics.md` examples to `<USERNAME>` placeholder syntax.
- **No real identifiers found in any generated document.**

## Open items (carried from handoff, unchanged)

1. xrdp/XFCE login verification (needs live WSL + `mstsc` from `<HOSTNAME>`)
2. Docker Desktop install after `{MSI_PRODUCT_CODE}` removal (code never supplied)
3. Engine build verification: `bake binary-smoketest`, optionally `bake dind`
4. `/^hack/` — now resolved upstream (Renovate config); optional: re-grep at
   tag `docker-v29.10.2` and sibling repos (docker/cli, buildx, compose)
5. Application Docker setup — requirements discussion pending

## Running-log mode

- **2026-12-15**: User confirmed running-log mode — every action from this
  point onward gets appended to this log (timestamped entry per action).
  Entries added: this note + memory update recording the preference.

- **2026-12-15 (later)**: User screenshot confirms the MSI blocker —
  Docker Desktop installer 4.10.2 (247973) aborts with "MSI installation
  detected". Claim 1 upgraded UNVERIFIABLE → CONFIRMED in
  `verification-report-2026-12-15.md` (Addendum). Noted: isolated-shell
  registry scans were unreliable (virtualized/denied view) — superseded by
  user evidence. Recreated handoff deliverables `Find-DockerMsi.ps1` and
  `Uninstall-And-Install-Docker.ps1` in the workspace. Next step for user:
  run Find script from elevated PowerShell → get `{ProductCode}` → run
  Uninstall-And-Install script (or `msiexec /x {code}` + winget).
- **2026-12-15 (later 2)**: User hit msiexec help + exit code 4
  (= bad command-line syntax; uninstall did NOT run — likely unquoted
  `{GUID}` in PowerShell or placeholder left in place). Advised: use
  `Uninstall-And-Install-Docker.ps1 -ProductCode '{GUID}'`, or quoted
  `msiexec.exe /x '{GUID}' /qb /norestart /l* <log>`, or `cmd /c` to bypass
  PowerShell brace parsing; UninstallString from Find script can be reused
  with /I → /X. Success = exit 0/3010, then winget install (not the old
  4.10.2 exe). Answered context-window question: yes, safe — state lives in
  session log, verification report, and the two .ps1 files.
- **2026-12-15 (later 3)**: User asked to mark the Docker MSI issue
  **UNRESOLVED**. Done: `verification-report-2026-12-15.md` Addendum now
  carries an explicit "Issue status: UNRESOLVED" block (blocker confirmed,
  uninstall not yet successful — last attempt exit code 4) with the next
  step recorded; Claim 1 verdict cell updated to "CONFIRMED (fact); fix
  UNRESOLVED". Claim verdict stays CONFIRMED because the blocker's
  existence is screenshot-proven; only the *fix* is outstanding.
- **2026-12-15 (later 4)**: Verified Docker/WSL server-side checks pass —
  `~/.xsession` = `xfce4-session`, `/usr/bin/xfce4-session` present,
  `xrdp` + `xrdp-sesman` both `active`, port 3390 LISTEN. `docker --version`
  → 29.10.2 and `hello-world` ran, but `wsl -l -v` shows only `Ubuntu` and
  `Unsloth-Engines-b2b336ea` (no `docker-desktop`), so that output is the
  pre-existing apt `docker-ce` engine. **Open item 2 remains open.**
  winget found Docker Desktop 4.102.0 and verified the hash, but the install
  aborted with `exit code 4`. Advised: run the installer in the GUI (not
  `--quiet`) to surface the real error; check `HypervisorPresent`, the
  `VirtualMachinePlatform` feature, pending-reboot flags, and leftover
  `C:\Program Files\Docker` paths. A generated `Docker-Desktop-Diagnose.ps1`
  was created but the user could not run it (file lives in the assistant
  workspace, not their machine) — recorded as a delivery failure, see below.
- **2026-12-15 (later 5)**: User set a standing preference — *keep things
  simple, no unnecessary complexity, reproducibility above all*. The elaborate
  status-bar diagnostic was superseded by a short set of single-line commands.
- **2026-12-15 (later 6)**: Env-file strategy decided for open item 5 —
  **keep both** the plain `.env` + compose example *and* the Varlock
  (github.com/dmno-dev/varlock) example, so readers can see outputs and
  evidence for each. (Note: referred to by the user as "VaultLock"; the
  project credited in the Toolwisz README is **Varlock**.) Not yet applicable
  — no `.env` files exist in the current Docker/xrdp path.
- **2026-12-15 (later 7)**: Added `docs/guides/powershell-fault-tolerance.md`.
  Documents click-to-run `.cmd` wrappers, `.ps1` header hardening, an agreed
  exit-code table, copy-paste rules for docs, and the WSL/bash equivalent.
  Written against four failures actually observed this session (bash pasted
  into PowerShell; multi-line block scrambled at the `>>` prompt; `-File`
  relative path not found; Run-with-PowerShell window closing instantly).
- **2026-12-15 (later 8)**: Language-folder scope agreed — **Step 1 only**
  (create the six folders + a one-page translated index each), NOT the full
  30-file guide translation. `docs/guides/` stays canonical so existing
  README links do not break. Step 1 was started but **not completed**: the
  first write failed with `FileNotFoundError: docs/en/README.md` because the
  language subdirectories had not been created. Folders remain absent.
- **2026-12-15 (later 9)**: Added `docs/uk/testing.md` — a Ukrainian testing
  README covering clean-environment runs, click-to-run `.cmd` verification,
  copy-paste testing, exit codes, CRLF detection in WSL, a test matrix, and a
  pre-publish checklist. Placeholder convention applied throughout
  (`<HOSTNAME>`, `<USERNAME>`, `<SRC_DIR>`, `<BUNDLE_DIR>`, `<GUID>`); no real
  identifiers recorded.
- **2026-12-15 (later 10)**: Step 1 completed. Created the six language
  folders `docs/{en,uk,ur,pa,ps,sd}/`, each with a one-page `README.md` index.
  `docs/guides/` remains the canonical source, so no existing README link
  breaks. Non-English indexes carry an explicit "translation not reviewed by a
  native speaker" marker; RTL note added for `ur`, `pa`, `ps`, `sd`.
- **2026-12-15 (later 11)**: Discovered a sixth guide in `docs/guides/` that
  was not in the earlier inventory — `xrdp-auth-and-keploy-github.md`
  ("xrdp Login Fix + Keploy/GitHub Setup"). All six indexes and the README
  Guides list regenerated to include it.
- **2026-12-15 (later 12)**: README "Structure" block rewritten to match the
  real tree (language folders now exist) plus a note that guides live once in
  `docs/guides/`. Link check run: **56 relative links across `docs/`, 0
  broken**; 8 README guide links, all resolve.

## Language folders (end of session)

- **2026-12-15 (later 14)**: Added **Step 5 — clean reinstall (escalation
  ladder)** to `docs/guides/xrdp-auth-and-keploy-github.md`: four tiers
  (0 restart services · 1 reset session config · 2 purge/reinstall xrdp+XFCE ·
  3 rebuild distro), with evidence capture before any tier and an explicit
  "do not rebuild to fix a password" warning.
- **2026-12-15 (later 15)**: Assessed NixOS as an Ubuntu replacement.
  NixOS-WSL (`nix-community/NixOS-WSL`) is a **community** prebuilt image, not
  official NixOS; it registers as a second distro rather than converting
  Ubuntu. Verified `services.xrdp.{enable,port,defaultWindowManager,
  openFirewall,sslCert,sslKey,audio,package}` and the per-user `~/startwm.sh`
  override. **Not verified:** the NixOS-WSL module option for WSL/systemd
  behaviour, and whether Keploy's `curl | bash` installer works without FHS.
  Decision deferred — recommend keeping Ubuntu as the verified baseline and
  documenting NixOS separately.
- **2026-12-15 (later 17)**: Built log anonymisation so evidence can be shared
  without identifiers. New files: `scripts/anonymize.py` (cross-platform, reads
  stdin or files, never modifies input), `scripts/Anonymize.cmd` (click-to-run
  wrapper), and regression fixtures `scripts/samples/sample-prompt.log` +
  `expected.safe.log`. Replaces account name -> `<USERNAME>`, computer name ->
  `<HOSTNAME>`, plus email/IPv4/GUID by default; `--extra NAME=PLACEHOLDER` for
  anything it cannot infer; `--show` prints the active rules; `--report` prints
  per-placeholder counts.
  Two real bugs found and fixed during testing: `getpass.getuser()` raising
  `OSError` in a stripped environment, and the hostname being mapped to
  `<USERNAME>` instead of `<HOSTNAME>`. Also fixed the `.cmd` wrapper, whose
  first version merged `--report` counts into the output file.
  Verified: sanitisation correct, **idempotent** (second pass = no differences),
  output matches the expected fixture, bad arguments exit 2.
- **2026-12-15 (later 18)**: Documented as **Part 6** of
  `docs/guides/powershell-fault-tolerance.md`; pre-publish checklist renumbered
  to Part 7 and gained an anonymisation step. Cross-reference in
  `xrdp-auth-and-keploy-github.md` updated. Known limitation recorded: the tool
  matches known strings only, so `--show` must be read before trusting a file.
- **2026-12-15 (later 16)**: Item 1 resumed. Re-confirmed the assistant shell
  cannot execute WSL (`wsl -l -v` → `Wsl/E_ACCESSDENIED`), so all Item 1 steps
  must be run by the user; handed a minimal 4-step sequence.
- **2026-12-15 (later 13)**: Opened **item 1 — xrdp login verification**.
  Confirmed the two scripts referenced by
  `docs/guides/xrdp-auth-and-keploy-github.md` actually exist in the repo
  (`Run-Validate-WslDesktop.cmd`, `Validate-WslDesktop.ps1`) — no dangling
  reference, unlike the winutil attribution case. Server-side checks already
  pass (session file, XFCE binary, both services active, port 3390 LISTEN), so
  what remains is the client-side connect: `whoami` → mstsc with the plain
  lowercase username and a blank Domain field.

```
docs/
├── en/README.md      # index, 6 guides
├── uk/README.md      # index, 6 guides  + uk/testing.md (Ukrainian, new)
├── ur/README.md      # index, 6 guides  (RTL)
├── pa/README.md      # index, 6 guides  (RTL)
├── ps/README.md      # index, 6 guides  (RTL)
├── sd/README.md      # index, 6 guides  (RTL)
└── guides/           # 6 guides, English, canonical
```

- **2026-12-15 (later 8)**: User asked to check an `.msi` file — none found in
  workspace or reachable profile dirs (sandbox access-limited). User then
  pasted "a signature" string: turned out to be `keploy mock status`, a
  documented read-only Keploy CLI diagnostic — assessed **safe**. Verified
  "Keploy" is a legitimate open-source project (VS Code ext `keploy.keployio`);
  gave publisher-ID verification steps (typosquat caution) since sandbox
  cannot read the user's extension folder.
- **2026-12-15 (later 9)**: Diagnosed Remote Desktop error 0x204 from user
  screenshot: mstsc was configured to `localhost:8080`. Isolated-shell checks:
  nothing listening on 8080/3389 on the Windows host; Windows RDP hosting off;
  host is Windows 11 Pro (build 26300). `wsl -l -v` from sandbox →
  E_ACCESSDENIED (same as before). Per this log (later 4), the user's xrdp
  desktop listens on **3390** inside WSL — correct mstsc target is
  `localhost:3390`, and the Username field must hold the **Linux** account,
  not the Windows computer name. Flagged `localhost:8080` origin as unexplained
  (possible red flag); user did not identify the source. Created
  `wsl-ubuntu-setup-guide.md` (install → WSLg → xrdp) and annotated it: for
  this machine only Part 3.4 (connect to `localhost:3390`) is new information;
  Parts 1–3.3 are already done per the environment notes above.

- **2026-12-15 (later 10)**: User reported xrdp authentication failure at
  `localhost:3390` and asked to "delete and regen". Advised against wiping:
  xrdp auth uses the WSL Linux account, so the fix is a password reset
  (`wsl -d Ubuntu -u root passwd <LINUX_USER>` or `passwd` in Ubuntu), exact
  `whoami` username in mstsc, blank Domain; fallback diagnosis via
  `/var/log/xrdp-sesman.log`. Also covered Keploy+GitHub setup: `keploy login`
  (browser sign-in via GitHub at app.keploy.io), `keploy mock status` verify,
  and `keploy mcp-install --editor github-copilot` for MCP wiring; offered
  GitHub Actions CI setup as a follow-up. User must run these — sandbox has no
  WSL access (E_ACCESSDENIED).

- **2026-12-15 (later 11)**: Created `docs/guides/xrdp-auth-and-keploy-github.md`
  — README for the two step-sets from later 10 (xrdp password-reset login
  fix + Keploy GitHub sign-in), written goal-first with constraints and
  expected output, placeholder syntax throughout (`<LINUX_USER>`, `<HOSTNAME>`),
  plus a symptom/fix table and safety notes. Cross-references
  `wsl-ubuntu-setup-guide.md` for the underlying WSL/xrdp install.

- **2026-12-15 (later 12)**: Linked the new guide for discoverability, per
  user request: added two bullets to `README.md` → Guides (xrdp/Keploy guide +
  the root `wsl-ubuntu-setup-guide.md`) and a "Related guides" section to
  `wsl-ubuntu-setup-guide.md`. No other README sections touched (Structure
  block, attributions, language sections unchanged).

- **2026-12-15 (later 13)**: Attempted to verify the xrdp endpoint from the
  sandbox: `netstat` shows **no listener on 3389/3390** on the Windows side;
  raw-socket probe and PowerShell (`Test-NetConnection`) both **blocked by
  sandbox safety rules**; `wsl` remains E_ACCESSDENIED. Verification therefore
  handed to user: `wsl -l -v` → `systemctl status xrdp` → `ss -tlnp | grep
  3390` inside Ubuntu → `Test-NetConnection 127.0.0.1 -Port 3390` in PowerShell
  → mstsc to `localhost:3390`. Note: with WSL2 NAT, a listening xrdp should
  appear as a Windows-side localhost:3390 forward only while the WSL VM is up.

- **2026-12-15 (later 14)**: Created `Validate-WslDesktop.ps1` +
  `Run-Validate-WslDesktop.cmd` per user request ("full run script +
  validation"), built to the `powershell-fault-tolerance.md` conventions:
  click-to-run wrapper, `Start-Transcript` logging, exit-code table
  (0/1/3/4), placeholder guards, read-only by default with optional `-Fix`
  (enables+starts xrdp via `sudo -n`). Nine checks: wsl.exe → distro
  registered → distro boots → xrdp installed → `~/.xsession` → xrdp active →
  port 3390 listening in WSL → port 3390 reachable from Windows → Keploy CLI
  + signed-in (`keploy login --show`). Added an "Automated validation" section
  to `docs/guides/xrdp-auth-and-keploy-github.md`. **Caveat recorded in the
  guide:** scripts are untested on a live machine — sandbox blocks `wsl`
  and PowerShell; first real run doubles as fault-tolerance checklist step 1.

- **2026-12-15 (later 15)**: User ran the validation wrapper in their own
  PowerShell 7.6.11 profile session and hit two issues, neither caused by the
  script itself:
  1. **zoxide warning** (`WARNING: zoxide is not installed. Run setup.ps1...`):
     their `$PROFILE` initializes zoxide (prompt/theme integration) but the
     zoxide **binary is not installed** on the machine — the profile guard
     warns at every shell start. Fix: `winget install ajeetdsouza.zoxide`
     (then restart the shell) or remove the zoxide init block from `$PROFILE`.
     Same profile also reported a slow load (3782 ms), consistent with the
     theme + missing-dependency init.
  2. **`Run-Validate-WslDesktop.cmd` not recognized**: the script files live
     in the assistant workspace, not on the user's machine — this is a repeat
     of delivery failure #5 (generated files unreachable). Additionally the
     user pasted the usage line verbatim into PowerShell: a bare filename
     needs the `.\` prefix in PowerShell (cmd-only behavior), and `REM ...`
     is a cmd comment — invalid in PowerShell. Correct invocation after
     downloading both files to one folder:
     `.\Run-Validate-WslDesktop.cmd -Fix`.
  Advised user accordingly; pwsh 7.6.11 itself is compatible (script needs
  5.1+).

## Delivery failures observed (feed into the fault-tolerance guide)

| Failure | Cause | Now mitigated by |
|---------|-------|------------------|
| Bash script pasted into PowerShell → ~200 parse errors | No shell guard | Rule 2 (language fences) + `$IsWindows` guard in guide Part 2 |
| Multi-line block pasted at `>>` ran out of order | Console continuation | Rule 1 (one statement per line) |
| `powershell -File .\Script.ps1` → path not found | Relative to caller CWD | Rule 3 (`%~dp0` / `$PSScriptRoot`) |
| Generated `.ps1` unreachable by the user | File written to assistant workspace | Deliver as inline code blocks, not files, unless a download link is confirmed |
| Right-click *Run with PowerShell* closes instantly | No `pause`, execution policy | Part 1 `.cmd` wrapper |

## Workspace inventory (end of session)

```
Z:\
├── README.md                          # Toolwisz (6 languages)
├── README_preview.html                # GitHub-style preview
├── verification-report-2026-12-15.md  # claim verification evidence
├── session-log-2026-12-15.md          # this file
├── gh-markdown.css                    # preview stylesheet artifact
├── Docker-Desktop-Diagnose.ps1         # status-bar diagnostic (superseded, kept)
├── Find-DockerMsi.ps1                  # locate blocking Docker MSI
├── Uninstall-And-Install-Docker.ps1    # uninstall blocker -> install Desktop
├── docs\guides\
│   ├── linux-basics.md
│   ├── nixos-gui-over-cli.md
│   ├── powershell-fault-tolerance.md   # NEW this session
│   ├── powershell-vscode.md
│   └── remove-copilot.md
└── moby-verify\                       # shallow moby/moby clone (kept)
```

## 2026-12-15 - Added SECURITY.md
- Inspected repo root; no SECURITY.md or .github/ folder existed before.
- Added SECURITY.md at repo root, adapted from the GitHub template to match
- Toolwisz guidelines: docs-first, main = supported, English canonical,
- fork/branch/PR fix flow.
- Placeholders used per convention: <SECURITY_EMAIL>, <RESPONSE_DAYS>.
- Noted: README links to CONTRIBUTING.md and LICENSE, which do not exist yet.
- Verified SECURITY.md content via type - 57 lines, correct.

## 2026-12-15 - License verification + LICENSE + attribution tags
- Verified upstream licenses online: Varlock = MIT (2026 DMNO Inc., via GitHub API);
- Unsloth = Apache-2.0 (Studio UI: AGPL-3.0); winutil = MIT (2022 CT Tech Group LLC).
- Created LICENSE at repo root (MIT, (c) 2026 Toolwisz contributors).
- README attributions: added verified upstream-license tags to Varlock, Unsloth, winutil.
- winutil kept per maintainer decision despite no docs/ reference (README-only credit).
- All three upstream licenses compatible with Toolwisz MIT.

## 2026-12-15 - Repo set up for review
- git init -b main; local identity set to placeholder (no1likesahero / <EMAIL>) - amend before publishing.
- Created .gitignore: excludes moby-verify/, unsloth-tmp/, .unsloth_attachments/,
- preview artifacts, session-log-*.md, verification-report-*.md (all kept on disk).
- Created CONTRIBUTING.md from README guidelines (docs-first, English canonical,
- safety rules, placeholders, SECURITY.md pointer, MIT license note).
- Initial commit 15c91b7: 28 files, 2880 insertions. Working tree clean.

## 2026-12-15 - GitHub-style repo preview
- Generated repo-preview-2026-12-15.html via unsloth-tmp/make_repo_preview.py
- Renders tracked file tree + README, CONTRIBUTING, SECURITY, LICENSE in GitHub styling.
- Added repo-preview-*.html to .gitignore (preview artifact, kept on disk).

## 2026-12-15 - Logo drafts
- No logo existed in repo (README uses badges + shield emoji only).
- Drafted 3 SVG concepts in unsloth-tmp/logo-drafts.html (gitignored scratch):
- 1 Shield Prompt (shield + terminal prompt), 2 Shield Docs (book in shield),
- 3 Wordmark Toolwisz (shield + bold text, italic accent z).
- Awaiting user pick before finalizing assets/logo.svg + README header wiring.

## 2026-12-15 - Cowboy hat logo request
- User spec: brown cowboy hat + name in orange. Name assumed = Toolwisz.
- Drafted 2 layouts in unsloth-tmp/logo-draft-cowboy.html (gitignored):
- A stacked (hat above name), B side-by-side banner; light + dark previews.
- Awaiting confirmation: name, layout, orange shade, font style.

## 2026-12-15 - Logo finalized (cowboy hat, stacked, burnt orange
- User confirmed: stacked layout + burnt orange (#CC5500).
- Created assets/logo.svg (brown cowboy hat, dark band, orange Toolwisz wordmark).
- README header: added <img src=assets/logo.svg width=200> above title.
- Regenerated repo-preview-2026-12-15.html; committed b5d52cb (2 files).

## 2026-12-15 - Logo PNG previews
- Rendered logo-preview-light.png / logo-preview-dark.png via
- unsloth-tmp/render_logo_png.py (PIL, absolute Windows font path fix).
- Verified visually: hat geometry + burnt orange wordmark render correctly.

## 2026-12-15 - Quill-style wordmark
- Switched logo text to handwritten ink-pen style (Ink Free, Inkfree.ttf).
- Baked glyph outlines into assets/logo.svg as vector paths via fontTools
- (unsloth-tmp/bake_logo_text.py) so rendering is font-independent; size 100px,
- width 366.6px, baseline y=392, fill #CC5500 preserved.
- Re-rendered logo-preview-light/dark.png with matching font; verified visually.
- Commits: 97f36f4 (bake), plus chore ignore for logo PNGs.
- Alternatives on this machine if wanted: Gabriola (calligraphy), Segoe Script.

## 2026-12-15 - Dark mode preview shown
- Displayed logo-preview-dark.png (bg #0d1117) to user; wordmark legible.
- Offered: brighten wordmark to #FB923C globally vs keep #CC5500; awaiting choice.

## 2026-12-15 - Drop shadow + placeholder label
- User chose drop shadow over black outline (outline would clog thin quill strokes).
- Baked shadow group into assets/logo.svg; re-rendered previews; 3-way comparison image made.
- Labeled logo as placeholder: README caption + alt/title, SVG aria-label.
- Commit after 3076fda; repo preview regenerated.

## 2026-12-15 - Dark mode for repo preview
- make_repo_preview.py now emits CSS-variable theme (GitHub dark palette #0d1117),
- follows prefers-color-scheme, plus fixed Light/Dark toggle button.
- Regenerated repo-preview-2026-12-15.html; verified toggle + dark CSS in output.

## 2026-12-15 - Hidden folders guide + Information section + identity
- Rewrote all 6 commit authors to no1likesahero@thewardstudios.cloud via
- unsloth-tmp/rewrite_authors.py (commit-tree plumbing; sh.exe blocked in sandbox).
- Added docs/guides/hidden-folders.md; linked from README Guides + docs/en table.
- Added README Information section: agelesslinux (no license declared),
- DoesItAgeVerify (BSD 2-Clause, 2026 Bryan Lunduke); contributor email set.
- .gitignore += logo-compare-*.png; preview regenerated; committed.
  
## 2026-12-15 - Information section: torvalds/linux & git/git  
  
- Verified licenses via GitHub API + COPYING files: torvalds/linux = GPL-2.0 only with Linux-syscall-note exception (SPDX "NOASSERTION" because of the custom exception); git/git = GPL-2.0 only.  
- Added both entries to README ?? Information section, cross-linked to linux-basics and hidden-folders guides.  
- Regenerated repo-preview-2026-12-15.html (light+dark).  
- Committed 32c1718 "docs: add torvalds/linux and git/git to Information section (licenses verified from COPYING)".  
  
## 2026-12-15 - GNOME Ubuntu on Windows guide  
  
- New guide docs/guides/gnome-ubuntu-on-windows.md, written as the chronological order of events: 1) Docker Desktop blocked by leftover "Docker Sandboxes" MSI -> Find-DockerMsi.ps1 -> msiexec /x -> winget reinstall; 2) stale Docker 18.09 in WSL purged, modern CE installed; 3) WSL2 Ubuntu + WSLg single-app GUI; 4) xrdp black screen from startplasma-x11 exit 127 -> xfce4-session fix; 5) xrdp moved to port 3390, plain USERNAME login; 6) systemd via /etc/wsl.conf + Docker WSL integration.  
- Placeholders used per convention: <USERNAME>, <HOSTNAME>, <MSI_PRODUCT_CODE>.  
- Linked from README Guides + docs/en index; removed a duplicated xrdp guide bullet in README.  
- Regenerated repo-preview-2026-12-15.html; committed 1757e44.  
  
## 2026-12-15 - Information section: riscv  
  
- Verified github.com/riscv via API: official verified org, "The Open-Standard Instruction Set Architecture", 80 public repos.  
- Linux implementation confirmed: mainline kernel supports riscv64; Debian 13 trixie first official riscv64 release (debian.org). Added to README Information section.  
- NOT added: github.com/arduinoimplementation - 404 as user and org, zero search matches; only near-hit is abandoned aharrys/MLX90614-ArduinoImplementation (2021, no license). Awaiting user clarification on intended Arduino target.  
  
## 2026-12-15 - Pending-verification labeling convention  
  
- CONTRIBUTING.md Ground rule 5: anything not fully tested must carry the label "pending verification" plus what was/wasn't tested; label removed once verified.  
- Applied label to 4 spots: gnome-ubuntu-on-windows.md (current-state summary, from handoff notes), xrdp-auth-and-keploy-github.md (validator not yet run live), nixos-gui-over-cli.md (XFCE plan pending hardware), wsl-ubuntu-setup-guide.md (machine-state note per prior session log).  
- Regenerated repo preview; committed.  
  
## 2026-12-15 - SECURITY.md reporting email  
  
- Supplied by user: security@thewardstudios.cloud replaced <SECURITY_EMAIL> in SECURITY.md as a mailto: link.  
- Still open: <RESPONSE_DAYS> on line 36.  
- Committed; preview regenerated.  
  
## 2026-12-15 - SECURITY.md response target  
  
- <RESPONSE_DAYS> replaced with "best effort, target 7 days" per user decision. All SECURITY.md placeholders now resolved.  
- Committed; preview regenerated.  
  
## 2026-12-15 - GitHub remote configured  
  
- Added remote origin = https://github.com/no1likesahero/AI-coding-helper.git  
- Push blocked in sandbox: no gh CLI, no stored credentials, no token; credential helper cannot run (sandbox blocks sh.exe). User to push from their own terminal.  
