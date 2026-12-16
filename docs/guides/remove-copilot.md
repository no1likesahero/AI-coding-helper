# Removing GitHub Copilot from VS Code and Visual Studio

A clean, reversible guide for developers who prefer to work without AI
completion in their editor. Nothing here is destructive: Copilot can be
reinstalled at any time from the Visual Studio Marketplace.

---

## VS Code

### Option 1 — UI

1. Open the **Extensions** panel (`Ctrl+Shift+X` / `Cmd+Shift+X`).
2. Search for `GitHub Copilot`.
3. Click the gear icon on **GitHub Copilot** → **Uninstall**.
4. Repeat for **GitHub Copilot Chat** (separate extension).
5. Restart VS Code.

### Option 2 — Command line

```bash
code --uninstall-extension GitHub.copilot
code --uninstall-extension GitHub.copilot-chat
```

> Note: `GitHub.copilot` is the extension identifier, not the display name.

### Option 3 — Keep it installed, but disabled

If you only want it off for certain projects, use
**Extensions → GitHub Copilot → Disable (Workspace)** instead of
uninstalling — the setting is per-workspace and trivially reversible.

### Verify

- `Ctrl+Shift+P` → **Developer: Show Running Extensions** should list no
  Copilot entries.
- The status bar should no longer show the Copilot icon.

---

## Visual Studio — all versions, installer, and uninstaller

Copilot in Visual Studio has been delivered differently across versions, so
the removal path depends on what you're running. (Sources: Microsoft Learn's
[manage Copilot installation and state](https://learn.microsoft.com/en-us/visualstudio/ide/visual-studio-github-copilot-install-and-states?view=visualstudio)
and [extension management docs](https://learn.microsoft.com/en-us/visualstudio/ide/finding-and-using-visual-studio-extensions?view=visualstudio).)

### Visual Studio 2022 (17.10+)

Copilot is **bundled with the IDE** (the `MyGitHub` / GitHub package), not a
standalone Marketplace extension:

1. **Extensions → Manage Extensions** → search **GitHub Copilot**.
2. If an **Uninstall** button is offered, use it and let the installer apply
   changes on restart.
3. **If it cannot be uninstalled** (a known limitation in some 2022 builds —
   users have reported the entry is not removable): **disable** it instead.
   Click the **Copilot badge** in the IDE → management options, or toggle it
   off in Manage Extensions. Disabling stops completions and the chat pane;
   the menu entry itself may remain (see the StackOverflow thread on hiding
   the button).
4. Via the **installer**: **Tools → Get Tools and Features…** opens Visual
   Studio Installer → **Individual components** tab → search *Copilot* —
   this is also the documented path for **resetting/reinstalling** it.

### Visual Studio 2019

Copilot came through the **GitHub Extension for Visual Studio**:

1. **Extensions → Manage Extensions → Installed**.
2. Select **GitHub Extension for Visual Studio** → **Uninstall** → restart.

### Visual Studio 2017 and earlier

No official Copilot support exists. If you see Copilot-like behavior, it's a
third-party Marketplace extension — remove it via **Manage Extensions**.

### Account-side cleanup (do this regardless of version)

Removing the client doesn't revoke server-side authorization:

1. On GitHub: **Settings → Code, planning, and automation → Copilot** —
   review and revoke device/IDE authorizations.
2. Optionally check **Settings → Applications** for granted OAuth access.
3. If you hold a Copilot subscription you no longer want, cancel it there too.

### Leftover files (optional, back up first)

- `%APPDATA%\Microsoft\VisualStudio` — per-instance settings/extensions
- `%LOCALAPPDATA%\Microsoft\VisualStudio` — component cache

Deleting these affects *all* extensions and settings, not just Copilot —
prefer leaving them unless you're doing a full clean reset.

### The uninstaller (removing Visual Studio entirely)

If the goal is to remove **Visual Studio itself**, not just Copilot:

1. **Visual Studio Installer → More → Uninstall** (per instance), or
2. **Settings → Apps → Microsoft Visual Studio → Uninstall**.
3. The Installer itself is removed separately (it persists after IDE
   uninstalls; uninstall it from Apps if you want it gone).
4. Residual profile folders are listed above — remove only with a backup.

### Verify

- **View → Other Windows**: no *GitHub Copilot Chat* entry.
- **Edit → IntelliSense** completions still work — removing Copilot does not
  affect the built-in C#/C++ engine.
- Typing code produces no gray ghost-text completions.
- GitHub's Copilot settings page shows no active device authorizations.

---

## Unreal Engine (for completeness)

Unreal Engine does not bundle GitHub Copilot. AI features in UE 5.9 are
Epic's own: the in-editor **Unreal MCP server** (experimental tooling) and
**Unreal Canvas** asset generation. If you want those off, they are plugin/
editor-feature level and governed by Epic's EULA rather than any Copilot
licence.

### Unreal Engine license tiers (as of December 2026)

> Last updated: 2026-12-15, verified against unrealengine.com/license and
> third-party summaries. Always confirm against the official EULA before
> making business decisions — Epic ships new EULAs regularly (a new one for
> UE 5.9 takes effect **December 10, 2026**).

| Tier | Terms (summarized) |
|------|--------------------|
| **Hobby / non-commercial & small revenue** | Free to use; no royalty until a product passes **USD 1M lifetime gross revenue** |
| **Commercial games** | **5% royalty** on gross revenue **above USD 1M per product** (lifetime, per product — not per year) |
| **Other commercial use** (non-game, e.g. film/virtual production) | Seat-based licensing, roughly **USD 1,850 per seat per year** |
| **Education** | Free for learning/teaching use |

Key agreements you accept when using Unreal Engine:

- The **EULA** governs the engine itself: redistribution limits, engine
  modifications, and restrictions on competing engine use.
- Royalty obligations attach to **products** (your games), not to the editor.
- AI features (MCP server, Canvas) are governed by the same EULA; using them
  does not change your royalty tier.
- Copilot, by contrast, is governed by **Microsoft/GitHub's terms** — a
  completely separate agreement that has no bearing on your Unreal license.

Removing Copilot from your editor therefore has **zero effect** on your
Unreal Engine licensing. The two agreements are independent.

---

## Why this guide exists

Removing an AI assistant is a legitimate workflow choice. If you do it,
this is a good moment to apply the repo's core themes:

- **Know what you removed** — telemetry and data-handling terms differ from
  classic IntelliSense; check the product terms if compliance matters to you.
- **Keep your artistic intent** — tools accelerate, they don't author.
- **Respect the ecosystem** — Copilot's presence in VS Code is why many MCP
  workflows (and projects like the ones credited in this README) exist at all,
  and the open-source community (Varlock, mcp-unreal-agent, ue5-mcp) is what
  makes alternative, inspectable tooling possible.

---

*Sources checked 2026-12-15: [unrealengine.com/license](https://www.unrealengine.com/license),
[What's changing in the Unreal Engine EULA with 5.9](https://www.unrealengine.com/news/whats-changing-in-the-unreal-engine-eula-with-5-9),
[UE License: 5% Royalty, Seats and Free Use](https://wiki.licenseware.io/wiki/unreal-engine-eula-royalties-and-seats/).*
