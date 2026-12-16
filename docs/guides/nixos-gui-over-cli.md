# NixOS GUI over CLI

Managing a NixOS desktop entirely from the command line. On NixOS this is
not a workaround — it is the native design: the whole system, GUI included,
is declared in text files and applied with one command, with built-in
rollback.

> **Status**: GNOME section = working workflow. XFCE hardware-revival
> section = **planned**, starter config below, results to be reported back.

---

## 1. Why CLI-only fits NixOS

- There is no "Settings" app hierarchy to click through; everything lives in
  `/etc/nixos/configuration.nix` (plus flakes/home-manager if used).
- Every change is **declarative**: text you can diff, version in git, and
  review before applying.
- Every `nixos-rebuild switch` creates a **generation** — a full rollback
  target if a change bricks the desktop.

## 2. Getting a shell when the GUI misbehaves

- **TTY**: `Ctrl+Alt+F2`–`F6` works even with a broken GUI.
- **SSH**: enable early, while the system is healthy:

```nix
services.openssh.enable = true;
```

## 3. GNOME workflow (current daily driver)

```nix
{ config, pkgs, ... }: {
  services.xserver.enable = true;              # enables the display stack
  services.displayManager.gdm.enable = true;   # GDM login manager
  services.desktopManager.gnome.enable = true;

  environment.systemPackages = with pkgs; [
    gnome-tweaks
    gnome-extension-manager
  ];

  # Declarative gsettings — the "GUI settings pages" as text:
  services.desktopManager.gnome.extraGSettingsOverrides = ''
    [org.gnome.desktop.interface]
    color-scheme='prefer-dark'
  '';
}
```

```bash
sudo nano /etc/nixos/configuration.nix   # edit
sudo nixos-rebuild switch                # apply (syntax errors caught first)
sudo nixos-rebuild list-generations      # safety net
sudo nixos-rebuild switch --rollback     # undo a bad change, from TTY
```

GNOME CLI superpowers:

- `gsettings list-recursively org.gnome.desktop.interface` — dump every
  setting the GUI would show.
- dconf is scriptable, so user-level tweaks stay in version control.

Known GNOME pitfalls:

1. **Extension breakage across major upgrades** — keep extensions minimal;
   rollback via generations if the shell breaks.
2. **Wayland-only by default** — fine on current drivers; NVIDIA users
   should test the X11 fallback or Plasma before blaming anything else.

## 4. Desktop comparison (NixOS lens)

| | GNOME | KDE Plasma 6 | Hyprland | XFCE |
|---|-------|--------------|----------|------|
| Style | Opinionated, minimal | Max customizable | Tiling, keyboard-driven | Classic, light |
| Display server | Wayland-first | Wayland + X11 | Wayland-only | X11 |
| Idle footprint | Medium | Low | Low | **Lowest** |
| NixOS support | First-class module | First-class module | home-manager module | First-class module |
| Best for | Polished daily driver | Customizers | Config-as-code fans | **Old hardware** |
| Main risk | Extension breakage | Option drift | DIY assembly | Dated UX |

## 5. XFCE for older hardware (planned)

**Goal**: bring older 64-bit machines back to life with a minimal, fast,
supportable NixOS + XFCE setup — documented here so results are reproducible.

### Hard constraint: 64-bit only

NixOS supports **x86_64/aarch64 and similar 64-bit platforms; 32-bit x86 is
no longer a supported platform**. "Older hardware" here means roughly
2007+ 64-bit machines. For pre-64-bit hardware, NixOS is not an option —
look at distros that still ship i386 instead.

### Starter configuration

```nix
{ config, pkgs, ... }: {
  services.xserver.enable = true;
  services.xserver.desktopManager.xfce.enable = true;
  services.displayManager.lightdm.enable = true;   # lightweight, pairs with XFCE

  # Keep it lean on old hardware:
  zramSwap.enable = true;          # compressed swap in RAM — big win on ≤4 GB
  services.openssh.enable = true;  # manage headless when the GUI struggles

  environment.systemPackages = with pkgs; [
    xfce.xfce4-terminal
    lightdm
    # minimal browser set — test what your target RAM can actually run
  ];
}
```

```bash
sudo nixos-rebuild switch
```

### Revival checklist (to be filled in as we test)

- [ ] Identify CPU architecture (`nix-shell -p ...` → check `uname -m` on a
      live ISO first) — must be x86_64.
- [ ] RAM budget: with zram, ~2 GB is workable; ≤1 GB will be painful even
      for XFCE + a modern browser.
- [ ] GPU: old Intel/AMD → use the open `modesetting` driver (default);
      avoid proprietary stacks on old cards.
- [ ] Strip services: no Bluetooth/CUPS/printing unless needed
      (`systemctl list-units --type=service` to audit what a fresh XFCE box
      runs).
- [ ] Measure idle RAM/CPU before and after, log it here.
- [ ] Test the rollback path deliberately: break a setting, restore from
      TTY, confirm generations work on *this* hardware.

### Why this fits the repo's themes

An old machine repurposed as a **sandbox/test box** is a perfect isolation
practice target: run untrusted code there, snapshot generations, and the
blast radius of any mistake is one dusty laptop, not your daily driver.

---

*Last updated: 2026-12-15. ⏳ **Pending verification:** the XFCE section is a
plan with a starter config — results pending hardware testing.*
