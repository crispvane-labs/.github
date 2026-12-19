# AGENTS.md — Crispvane Labs Organization Governance

This repository holds organization-wide Zero-PII governance, community health files (`CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`), and the public organization profile (`profile/README.md`) for `crispvane-labs`.

## Core Engineering & Governance Rules (Mandatory)

- **Zero-PII Hygiene:** Never commit Personal Identifying Information (PII) in source code, comments, docs, test fixtures, screenshots/image metadata, build artifacts, or commit messages. This includes personal legal names, personal emails, street addresses, phone numbers, local OS usernames or home-directory paths, personal analytics/account IDs, or secrets/tokens.
- **Commit Identity:** Use a neutral contributor name and a GitHub `noreply` email (e.g. `Crispvane Labs Contributors <contributors@users.noreply.github.com>`).
- **Minimal Permissions & Dependencies:** Keep runtime dependencies minimal or zero where possible; request only the narrowest permissions required for the single stated purpose.
- **Security & CI Hygiene:** Pin third-party GitHub Actions to full commit SHAs, keep secrets out of version control, and never add telemetry or tracking.
- **Documentation Integrity:** Preserve existing comments, docstrings, and licence headers unrelated to your change.
- **Before Opening a PR:** Run the repository's verification commands below and confirm a clean `git status` with no untracked build/test artifacts.

## Repository-Specific Guidelines

- Keep `profile/README.md` synchronized with public repositories, stacks, and licences across `crispvane-labs`.
- Preserve legal and IP provenance clauses in `CONTRIBUTING.md` (Australian *Copyright Act 1968* (Cth) and Australian Consumer Law notices) unless explicitly asked to revise them.
- Verify links point to official `https://www.crispvanelabs.com/` URLs where applicable.
