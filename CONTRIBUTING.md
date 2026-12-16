# 🤝 Contributing to Toolwisz

Thanks for helping keep Toolwisz safe, accurate, and multilingual.

## Ground rules

1. **Docs first.** Every section of the README is a summary; the
   authoritative detail lives in [`docs/`](docs), versioned alongside the
   code it describes.
2. **English is canonical.** Guides live once, in `docs/guides/`. Language
   folders (`docs/en/`, `docs/uk/`, `docs/ur/`, `docs/pa/`, `docs/ps/`,
   `docs/sd/`) hold one-page indexes that link to the guides — never copy a
   guide into a language folder, or links will break when translations land.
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
