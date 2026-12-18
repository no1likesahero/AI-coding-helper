<!-- Pending verification: accessibility claims below are goals, not audited
     results. Remove this note only after a live audit. -->

# Accessibility Statement

Toolwisz aims to be usable by everyone, including people who rely on
assistive technologies. This statement follows the structure recommended
by the Open Source Guide ("Start with an accessibility statement").

## Goals

- Target conformance with **WCAG 2.1 Level AA** for all rendered
  documentation (GitHub-rendered Markdown), where feasible.
- Accessibility reports are treated as **expertise, not complaints**.
- This is a stated goal, not an audited claim. No formal accessibility
  audit has been performed yet.

## Contributor Requirements

Contributors should follow these basics in every guide and page:

1. **Structure:** one H1, logical heading order, no skipped levels.
2. **Links:** descriptive link text (never bare "click here"); anchors
   that make sense out of context.
3. **Images:** meaningful `alt` text on every image; decorative images
   get empty alt.
4. **Code:** fenced blocks always name the language; commands one per
   line where possible.
5. **Tables:** header row present; no information conveyed by color alone.
6. **Language:** pages declare their language where the platform allows
   (relevant for the `docs/<lang>/` pages).

## Supported Environments

Documentation is written for:

- GitHub's rendered Markdown (light and dark themes)
- Plain-text viewing (guides must remain readable without rendering)
- Screen readers: not yet tested — **Pending verification**
- Keyboard-only navigation: not yet tested — **Pending verification**

## Reporting Accessibility Bugs

Open an issue using the **Documentation feedback** template, or contact
the maintainer directly:

- Email: [security@thewardstudios.cloud](mailto:security@thewardstudios.cloud)
  (same address as Code of Conduct reports, per maintainer decision)
- Please include: page path, assistive technology used (if any), and
  what barrier you hit.

## Known Limitations

- Non-English pages (`docs/uk/`, `docs/ur/`, `docs/pa/`, `docs/ps/`,
  `docs/sd/`) are marked "Pending verification" and have not been
  reviewed by native speakers; their accessibility conformance is
  therefore unknown. RTL pages (`ur`, `pa`, `ps`, `sd`) have not been
  checked for direction-specific rendering issues.
- The logo (`assets/logo.svg`) is a placeholder image; its contrast and
  alt-text handling have not been audited.
