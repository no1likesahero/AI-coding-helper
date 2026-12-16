# PowerShell in VS Code — and How I Got Here

> **Note on this section**: the "How I got here" intro is a draft narrative
> based on the project's origin (Windows + PowerShell first, then Linux/NixOS,
> then this repo). Edit it with your real steps before publishing.

---

## 1. How I got here (draft)

Every toolchain starts somewhere. Mine started on **Windows**, where the
shell you get by default is **PowerShell** — not because I chose it, but
because it was already there. The natural next step was an editor that
treated PowerShell as a first-class language instead of plain text:
**VS Code with the PowerShell extension**. From there:

1. Writing and debugging scripts in VS Code instead of notepad-and-prayer.
2. Learning that the shell has sharp edges (execution policy, quoting,
   `Invoke-Expression`) — the start of the *safe coding* half of this repo.
3. Getting curious about what else was on the machine: **WSL2**, then real
   Linux, then **NixOS** with its CLI-only desktop (see
   [linux-basics.md](linux-basics.md) and
   [nixos-gui-over-cli.md](nixos-gui-over-cli.md)).
4. Ending up here: a documentation system about working safely with the
   tools you actually have access to — **Toolwisz**.

The point of this guide: PowerShell + VS Code is not a "beginner toy"
path you graduate from. It is a legitimate, scriptable, auditable workflow —
if you use it deliberately.

## 2. PowerShell in one paragraph

PowerShell is Microsoft's shell and scripting language: object-based
pipelines (you pass objects, not text), a large cmdlet ecosystem
(`Verb-Noun`, e.g. `Get-Process`), and since **PowerShell 7** it is
cross-platform (Windows, Linux, macOS) and open source. On Windows it is
the default admin shell; on Linux it is just another tool you can install —
which fits this repo's theme of making every tool in your kit work for you.

## 3. VS Code language support

VS Code's official docs for PowerShell:
**[code.visualstudio.com/docs/languages/powershell](https://code.visualstudio.com/docs/languages/powershell)**

The heavy lifting comes from the **PowerShell extension**
(`ms-vscode.powershell`, published by Microsoft, source at
[github.com/PowerShell/vscode-powershell](https://github.com/PowerShell/vscode-powershell)):

| Feature | What it gives you |
|---------|-------------------|
| Completions/IntelliSense | Cmdlet and parameter completion, including from modules |
| Syntax highlighting & navigation | Go to definition, find references, code folding |
| Script analysis | **PSScriptAnalyzer** runs in the background — style, potential bugs, security rules |
| Code formatting | Format document with analyzer-backed rules |
| Debugging | Breakpoints, step through, inspect variables in the running session |
| Integrated console | Run selections/lines in a PowerShell terminal inside the editor |

Setup is two steps: install VS Code, then install the PowerShell extension
from the Marketplace (it also works in any VS Code fork, e.g. Cursor or
VSCodium-with-marketplace-alternatives).

> Cross-check note: the feature list above reflects the long-stable
> capabilities of the extension; the VS Code docs page itself returned
> HTTP 403 to automated fetching when this guide was written (2026-12-15).
> Verify current details against the linked page.

## 4. Safe PowerShell habits (the repo's theme, applied)

### Execution policy is a feature, not an obstacle

```powershell
Get-ExecutionPolicy -List                 # see what's allowed where
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned   # sane default
```

- `RemoteSigned` lets local scripts run but requires a signature (or
  unblock) for downloaded ones.
- **Never** use `Unrestricted`/`Bypass` machine-wide to "fix" a script that
  won't run. Prefer per-invocation:
  `powershell -ExecutionPolicy Bypass -File .\script.ps1` — scoped to one
  process, not your whole system.

### Quoting and injection

PowerShell interpolates variables inside **double** quotes but not single:

```powershell
Write-Output "User: $name"     # $name is expanded
Write-Output 'User: $name'     # literal — safer for untrusted input
```

Never build commands from untrusted strings, and treat `Invoke-Expression`
(`iex`) as what it is: `eval`. If you see `iex $something` in a script you
didn't write, that is a finding, not a style preference.

### Lint before you run

```powershell
Install-Module PSScriptAnalyzer
Invoke-ScriptAnalyzer -Path .\script.ps1 -Severity Warning,Error
```

Same discipline as the repo's ASCII/input-validation lessons: static checks
before dynamic execution. In VS Code the analyzer runs live in the editor,
so problems surface while you type.

### Secrets

- No passwords/tokens in scripts. Use the credential manager or environment
  injection — and see **Varlock** (credited in the README) for
  schema-validated, agent-safe `.env` handling.
- Remember: anything `Get-Content` can read, so can malware. `chmod`-equivalent
  ACLs on Windows: `icacls`.

### Constrained Language Mode (isolation angle)

Enterprise Windows adds **Constrained Language Mode** (via AppLocker/WDAC)
that restricts PowerShell to a safe subset — exactly the "least privilege for
shells" idea from [linux-basics.md](linux-basics.md) §5, applied to Windows.
If you're testing untrusted scripts, CLM or a VM is the equivalent of the
container ladder there.

## 5. Where this leaves you

PowerShell in VS Code gives you: a real language server, live security
linting, a debugger, and an integrated console — all before you've left the
editor. That is the whole Toolwisz argument in one toolchain: **the tools you
already have access to are enough, if you configure them deliberately.**

---

*Last updated: 2026-12-15. Links: [VS Code PowerShell docs](https://code.visualstudio.com/docs/languages/powershell),
[vscode-powershell](https://github.com/PowerShell/vscode-powershell),
[PSScriptAnalyzer](https://github.com/PowerShell/PSScriptAnalyzer).*
