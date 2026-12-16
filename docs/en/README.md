# Toolwisz — English

### What is this?

`Toolwisz` is a living documentation system, tightly coupled to this
repository's code, that helps developers learn:

- **Safe coding techniques** — input validation, least privilege, secret
  handling, and secure dependency management.
- **Isolation practices** — sandboxed execution, container hardening,
  network segmentation, and process separation for untrusted code.

### Structure

```
docs/
├── en/          # English  — language page
├── uk/          # Українська — language page + testing.md
├── ur/          # اردو — language page
├── pa/          # پنجابی — language page
├── ps/          # پښتو — language page
├── sd/          # سنڌي — language page
└── guides/      # Codebase walkthroughs & examples (English, canonical)
```

Each language folder holds its language page — a translated overview plus an
index linking to the guides. The guide files themselves live once, in
`docs/guides/`, so links never break when a translation lands.

### Contributing

1. Fork the repo and create your branch (`git checkout -b fix/your-fix`).
2. Add or update your language section.
3. Open a pull request.

---

Guides are published in **English**. This folder is the language entry point; the guide files themselves live in [`docs/guides/`](../guides) and are linked from every language folder.

| Guide | Title |
|-------|-------|
| [`linux-basics.md`](../guides/linux-basics.md) | How Linux Works — and How It Differs from Windows |
| [`remove-copilot.md`](../guides/remove-copilot.md) | Removing GitHub Copilot from VS Code and Visual Studio |
| [`nixos-gui-over-cli.md`](../guides/nixos-gui-over-cli.md) | NixOS GUI over CLI |
| [`powershell-vscode.md`](../guides/powershell-vscode.md) | PowerShell in VS Code — and How I Got Here |
| [`powershell-fault-tolerance.md`](../guides/powershell-fault-tolerance.md) | Fault-Tolerant PowerShell — Click-to-Run & Copy-Paste |
| [`xrdp-auth-and-keploy-github.md`](../guides/xrdp-auth-and-keploy-github.md) | xrdp Login Fix + Keploy/GitHub Setup |
| [`hidden-folders.md`](../guides/hidden-folders.md) | How Hidden Folders Work |
| [`gnome-ubuntu-on-windows.md`](../guides/gnome-ubuntu-on-windows.md) | Ubuntu + GNOME on Windows — From a Missing Docker MSI to a Working Linux Desktop |

---

← [Main README](../../README.md)
