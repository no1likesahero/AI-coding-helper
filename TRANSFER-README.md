# Transfer instructions (2026-12-16)

Extract this zip at the REPO ROOT of Toolwisz (currently named
AI-coding-helper on GitHub). Resulting layout:

```
.github/
  ISSUE_TEMPLATE/
    config.yml            <- blank_issues_enabled: false + contact links
    bug_report.yml        <- YAML issue form
    docs_feedback.yml     <- Markdown template (frontmatter)
ACCESSIBILITY.md
CODE_OF_CONDUCT.md
README-AI-disclosure-snippet.md   <- copy-paste into README, then delete
TRANSFER-README.md                <- delete after reading
```

## Before committing — checklists

1. **Contact address:** resolved — all reports (CoC + accessibility)
   go to security@thewardstudios.cloud per maintainer decision
   (2026-12-16). No remaining placeholders in any file.
2. **CoC adoption:** resolved — CODE_OF_CONDUCT.md is now the adapted
   **Contributor Covenant v3.0** (verified 2026-12-16 from
   contributor-covenant.org: v3.0 is current; licensed **CC BY-SA 4.0**).
   NOTE: the Covenant text stays CC BY-SA 4.0 — Toolwisz's MIT license
   does not cover this file; keep the Attribution section intact.
   Verified facts: active repo EthicalSource/contributor_covenant
   (license shows "Other"/NOASSERTION on GitHub, hence checking the
   official pages); v2.1 remains available as a previous version.
3. **Issue templates:** open a draft issue in the repo to confirm the
   chooser renders, blank issue is hidden (for read-only users), and
   contact links work. Write-access users will still see "Blank issue" —
   that is expected GitHub behavior, not a bug.
4. **Links:** config.yml uses the current repo name (AI-coding-helper);
   GitHub redirects after the rename to Toolwisz, so no change needed.
5. **Labels:** CONTRIBUTING.md and README.md should link to the two new
   root files (per Open Source Guide visibility guidance).
6. **Session log:** append these changes to session-log-2026-12-16.md.

## Verification status

Per Ground rule 5, all files carry "Pending verification" notes until:
- templates are exercised on a live issue, and
- accessibility goals are (or are not) audited.
