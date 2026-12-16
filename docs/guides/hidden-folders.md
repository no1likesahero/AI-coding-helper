# How Hidden Folders Work

*(English canonical guide. Language indexes link here — see `docs/<lang>/README.md`.)*

Repos look like they have mysterious invisible corners: `.git`, `.github`,
`.vscode`, `.gitignore`… This guide explains what “hidden” actually means on
each platform, why tooling loves dot-folders, and the safety rules that come
with them.

## Two different meanings of “hidden”

| Platform | Mechanism | Effect |
|----------|-----------|--------|
| Linux / macOS / WSL | **Dot prefix** — name starts with `.` | `ls` skips it by default; `ls -a` shows it. Purely a display convention. |
| Windows (cmd / Explorer) | **Hidden attribute** — a file flag | Explorer and `dir` skip it unless you ask; toggle with `attrib`. |
| Windows (dot files) | **Nothing** | A file named `.git` on Windows is just a normal file — no attribute, no special treatment. Git uses it anyway. |

Key point: **hidden is a display setting, not a permission and not encryption.**
Any process or user with read access can open a hidden folder instantly.

## Showing and hiding, per environment

```bash
# Linux / macOS / WSL
ls -a            # list everything, including dot entries
ls -la           # + permissions and details
```

```bat
:: Windows cmd
dir /a           # show hidden + system
dir /a:h         # hidden only
attrib +h myfolder   :: mark hidden (attribute, not dot name)
attrib -h myfolder   :: unhide
```

```powershell
# PowerShell
Get-ChildItem -Force                 # include hidden
Get-ChildItem -Force -Directory -Hidden
```

- **Windows Explorer:** View → Show → Hidden items.
- **WSL note:** Linux rules apply inside the Linux filesystem; Windows drives
  appear under `/mnt/c` and follow Windows attribute rules, not dot rules.

## Why repos are full of dot-folders

- **`.git/`** — the entire repository history database. Delete it and you
  delete your history. It is a folder like any other; the dot just keeps it
  out of casual listings.
- **`.github/`** — GitHub configuration: issue templates, workflows, CODEOWNERS.
- **`.vscode/`, `.devcontainer/`** — editor and dev-container settings kept
  next to the code they configure.
- **`.gitignore`** — not a folder, but part of the story: a plain text file
  listing patterns git should not track (build output, secrets, scratch files).

Git tracks dot-entries **regardless of platform hiding**: “hidden” never means
“untracked”, and “untracked” never means “hidden”. They are independent.

```bash
git status              # untracked dot-folders show up here
git check-ignore -v path/to/file   # why a path is ignored, and by which rule
```

## Safety rules (the Toolwisz part)

1. **Hidden ≠ safe, hidden ≠ backed up.** Do not mass-delete dot-folders as
   “cleanup”. `.git`, `.ssh`, `.gnupg` look like junk and are load-bearing.
2. **Hiding is not encryption.** Secrets inside dotfiles (`.env`, `.ssh/id_*`)
   are readable by anything that can read the directory. Use permissions,
   a secret manager, or schema-based config (see
   [Varlock](https://github.com/dmno-dev/varlock), credited in the README)
   instead of relying on the dot prefix.
3. **Check before you delete.** `ls -la` first, read what references the
   folder, then act. Irreversible removals get a backup first.
4. **Keep secrets out of git.** Add them to `.gitignore` *before* the first
   commit — a secret in history stays in history even after deletion
   (`git log -p` will still show it).
5. **Cross-platform collisions.** On Windows shares and WSL mounts, case and
   trailing spaces behave differently; a dot-folder that looks fine in Explorer
   can surprise a Linux toolchain. When in doubt, verify from the shell of the
   platform that will *use* the file.

## Quick reference

| Task | Command |
|------|---------|
| List hidden (Linux/macOS/WSL) | `ls -a` |
| List hidden (cmd) | `dir /a` |
| List hidden (PowerShell) | `Get-ChildItem -Force` |
| Mark/unmark hidden (Windows) | `attrib +h / -h <path>` |
| Why is this ignored? | `git check-ignore -v <path>` |
| Inspect a dot-folder safely | `ls -la <path>` (or `dir /a <path>`) |

---

← [Main README](../../README.md)
