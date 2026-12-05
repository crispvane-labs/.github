# Crispvane Labs — Organization Governance & Onboarding Guide

This Zero-PII reference guide outlines how to deploy the special `crispvane-labs/.github` repository, harden GitHub Organization baseline settings, onboard future collaborators (including age 13+ student/family accounts), and plan clean Australian legal transitions if projects are ever commercialised.

> **Repo Scope Note:** Keep this guide strictly Zero-PII whether stored locally or included inside `crispvane-labs/.github`. Never insert personal legal names, personal emails, street addresses, private Enterprise URLs, or local filesystem paths.

## 1. Deploying the Special `crispvane-labs/.github` Repository

GitHub automatically applies organization-wide profile and community health defaults from a **public** repository named `.github` inside the organization (`https://github.com/crispvane-labs/.github`):

- `profile/README.md` — Automatically renders as the public overview on `https://github.com/crispvane-labs`.
- `CONTRIBUTING.md` — Applies as the default contribution, Zero-PII, and Australian IP/Moral Rights policy across all repositories in `crispvane-labs` that do not define a repository-specific `CONTRIBUTING.md`.
- `CODE_OF_CONDUCT.md` — Applies organization-wide as a Zero-PII, minor-safe Contributor Covenant v2.1 behaviour standard routed through GitHub native reporting (zero personal email exposure).
- `SECURITY.md` — Applies as the default Private Vulnerability Reporting policy across all repositories.
- `PULL_REQUEST_TEMPLATE.md` — Applies as the default pre-merge Zero-PII, security, and Australian IP provenance checklist across all pull requests.
- `.github/ISSUE_TEMPLATE/config.yml`, `bug_report.yml`, & `feature_request.yml` — Guides issue reporters away from posting security disclosures or PII in public issues via structured Zero-PII YAML Issue Forms and links to Private Vulnerability Reporting and `CONTRIBUTING.md`.
- `LICENSE` — Standard verbatim SPDX `MIT` licence (`Copyright (c) 2026 Crispvane Labs Contributors`). Keep the file text verbatim so GitHub's `licensee` detector displays the standard `MIT license` badge. *(For repositories needing explicit patent-grant and patent-retaliation clauses, use standard SPDX `Apache-2.0` instead.)*

## 2. Recommended GitHub Organization Baseline Security Settings

Immediately after creating the `crispvane-labs` Organization, configure these organization-level defaults:

- **Member Privileges (`Settings -> Member privileges`):**
  - **Base permissions:** Set to **No permission** so every member receives access explicitly via scoped Teams or individual repositories (principle of least privilege).
  - **Repository creation / visibility changes / deletion:** Restrict repository deletion, transfers, and public visibility changes to **Organization Owners**.
- **Authentication Security (`Settings -> Authentication security`):**
  - **Require two-factor authentication (2FA)** for all organization members, billing managers, and outside collaborators.
- **Code Security & Analysis (`Settings -> Code security`):**
  - Enable **GitHub Private Vulnerability Reporting** by default across public repositories.
  - Enable **Secret Scanning** and **Push Protection** across public repositories to block accidental credential commits.
- **GitHub Actions & Billing Guardrails (`Settings -> Actions` & `Billing`):**
  - Set default `GITHUB_TOKEN` workflow permissions to **Read repository contents and packages permissions**.
  - Set organization/enterprise **spending limits to $0 USD** beyond included quotas until paid Actions/Packages/Copilot overages are explicitly approved.
- **Zero-PII Git Author Setup (Every Machine):**
  - Enable **Keep my email addresses private** and **Block command line pushes that expose my email** in each member's GitHub Email Settings.
  - On any fresh clone of this repository, run `./scripts/setup-zero-pii-git.sh` to activate `core.hooksPath = .githooks` and configure neutral `Crispvane Labs Contributors` `@users.noreply.github.com` commit metadata before the first commit.
  - Run `./scripts/verify-all-crispvane-repos.sh` from this repository prior to pushing to verify working-tree cleanliness, `core.hooksPath`, `noreply` commit histories, `< 50 MiB` limits, PNG metadata chunks, and Zero-PII hygiene across all local `crispvane-labs`-bound repositories.

## 3. Onboarding Future Student / Minor Personal Accounts (Ages 13–17)

When inviting a future personal GitHub account held by a minor (eligible from age **13+** under GitHub's Terms of Service):

- Confirm the member's personal GitHub profile uses a neutral handle and omits full legal name, school, suburb, email, and family relationships.
- Confirm **Keep my email addresses private** and **Block command line pushes that expose my email** are enabled before their first commit.
- Invite them into a dedicated scoped Team (for example, `sandbox-builders`) with access only to designated learning or collaborative repositories—**not** as an `Organization Owner`.
- Enable **Branch Protection / Rulesets** on shared repositories requiring at least one pull-request review before merging into `main` (building strong code-review habits while protecting main branches).
- Keep projects co-authored by a minor under standard permissive open-source licences (`MIT` or `Apache-2.0`).

## 4. Future Australian Legal & Commercialisation Trigger Checklist

No ABN, ASIC business name, or company registration is required while `crispvane-labs` operates purely as a non-trading workspace for open-source code, study, and personal/family governance. Before crossing into commercial activity in Australia, complete these gates:

- **Carrying on a Business (s 18 *Business Names Registration Act 2011* (Cth)):** Before trading, invoicing, selling paid software/extensions, or monetising commercially under `Crispvane Labs` in Australia, obtain an **ABN** and register **Crispvane Labs** (or **Crispvane**) as an ASIC Business Name (or incorporate a company).
- **Corporate Status Accuracy (s 156 *Corporations Act 2001* (Cth) & ACL s 18/29):** Never append `Pty Ltd`, `Ltd`, `Inc`, or `Corp` unless an actual registered company exists. Keep corporate suffixes out of the GitHub slug permanently to avoid rename/RepoJacking risk.
- **Trade Mark Protection (IP Australia):** Before commercial launch, re-verify availability and consider filing an Australian Trade Mark application for **CRISPVANE** / **CRISPVANE LABS** in **Class 9** (downloadable software/apps) and **Class 42** (software design, SaaS, and tech services).
- **Stewardship Assignment & Minor Ratification:** If assigning project stewardship into a future registered company or corporate trustee for a family trust, execute a written IP Licence Assignment / Deed of Assignment transferring Project Steward rights under `CONTRIBUTING.md` (and obtain written ratification after age 18 for any commercialised works co-authored while a contributor was under 18).
- **Australian Consumer Law Preservation:** Keep non-excludable consumer guarantee preservation wording intact whenever distributing software to Australian consumers.
