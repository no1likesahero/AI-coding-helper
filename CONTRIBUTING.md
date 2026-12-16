# 🤝 Contributing to Toolwisz

Thanks for helping keep Toolwisz safe, accurate, and multilingual.
Please also read our [Code of Conduct](CODE_OF_CONDUCT.md) and
[Accessibility statement](ACCESSIBILITY.md) — participation is governed by both.

## Ground rules

1. **Docs first.** Every section of the README is a summary; the
   authoritative detail lives in [`docs/`](docs), versioned alongside the
   code it describes.
2. **English is canonical.** Guides live once, in `docs/guides/`. Language
   folders (`docs/en/`, `docs/uk/`, `docs/ur/`, `docs/pa/`, `docs/ps/`,
   `docs/sd/`) hold that language's README page — a translated overview plus
   an index linking to the guides — never copy a guide into a language folder,
   or links will break when translations land. Non-English pages must carry
   the ⏳ Pending verification label until reviewed by a native speaker.
3. **Safety is the point.** Any command, script, or example you add must
   follow the repo's safety guidance: input validation, least privilege,
   secret handling, and isolation practices (see
   [`docs/guides/`](docs/guides)). Snippets added to PowerShell guides must
   pass the rules in
   [Fault-Tolerant PowerShell](docs/guides/powershell-fault-tolerance.md).
4. **No secrets, no real identifiers.** Use placeholders in all examples and
   logs (e.g., `<USERNAME>`, `<HOSTNAME>`, `<SECURITY_EMAIL>`).
5. **Label anything not fully tested: ⏳ Pending verification.** Any claim,
   command, or state summary that has not been tested on a live machine must
   carry the label `⏳ **Pending verification:**` followed by what *was* and
   *wasn't* tested (e.g., "reported by a prior session; not re-run here").
   Remove or update the label once the claim is verified — it is a marker for
   future testing, never a permanent disclaimer for untested advice.

## Supported versions (for testing use only)

> The versions below are recorded **for testing use only** — they describe what
> Toolwisz's docs and scripts were exercised against. They are not a support
> commitment, and guides must keep working (or document divergence) on other
> versions.

| Component | Version | Status |
|-----------|---------|--------|
| Git (Windows) | 2.56.1.windows.2 | ✅ verified in the authoring shell |
| Python (authoring tools) | 3.13.18 | ✅ verified in the authoring shell |
| Windows | 11 | ⏳ **Pending verification:** per prior-session handoff; not re-checked |
| WSL distro | Ubuntu (WSL 2) | ⏳ **Pending verification:** per prior-session handoff; `wsl -l -v` was access-denied in the authoring shell |
| Windows PowerShell | 5.1 | ⏳ **Pending verification:** reported by prior session artifacts; scripts target both 5.1 and 7.x |
| Docker Engine (source tree) | tag `docker-v29.10.2` (commit `d47b4722`) | ⏳ **Pending verification:** source clone used for reference, not a claimed installed version |
| xrdp (inside WSL) | distro-packaged; port 3390 | ⏳ **Pending verification:** per prior-session handoff |

Update this table when a version is actually tested, and remove the label once
verified (Ground rule #5).

## How to contribute

1. Fork the repo and create your branch:

   ```bash
   git checkout -b fix/your-fix
   ```

2. Add or update your language section, or improve a guide in `docs/guides/`.
3. Check links: every relative link in your edits must resolve from the file
   it lives in.
4. Open a pull request describing **what** changed, **why**, and **which
   language section** it affects.

## Reporting security issues

Do **not** open public issues for security problems — see
[`SECURITY.md`](SECURITY.md) for the private reporting process and scope.

## Attribution

New external projects referenced by Toolwisz should be added to the README's
🙏 Attributions section, with their verified upstream license checked first
(see the existing entries for the format).

## License

By contributing, you agree that your contributions are licensed under the
[MIT License](LICENSE).
