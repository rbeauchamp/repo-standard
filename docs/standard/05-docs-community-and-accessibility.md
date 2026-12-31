# 05 — Documentation, Community, Licensing & Accessibility

## Plain-English Overview

Great engineering fails if newcomers, reviewers, or license scanners cannot quickly understand what a repository does, how to install it safely, what license covers its files, or how to report a problem. This chapter sets one clean bar for licensing, third-party notices, community files, accessible-first writing, dynamic badges, SVGs, and GitHub Social Previews.

## 1. Licensing & Third-Party Notices

| Rule ID | Normative Requirement |
| :--- | :--- |
| `DOC-LICENSE-MIT` | Every `public-oss` repository (except bare personal profile READMEs) commits a root `LICENSE` file. MIT is the default open-source license, using the single canonical copyright holder line: `Copyright (c) <year> Richard Beauchamp` (avoiding inconsistent `<project> contributors` phrasing across sibling repositories). |
| `DOC-THIRD-PARTY-NOTICES` | Whenever `traits.vendored_third_party: true` (any upstream third-party source vendored in-tree—even public-domain code such as SQLite amalgamation in `rbeauchamp/vandv`), commit a root `THIRD_PARTY_NOTICES.md` listing each vendored component's exact file paths, upstream version, license or public-domain attribution, upstream URL, and cryptographic pin verification command (e.g., SHA-256 / SHA3-256 check). This prevents license scanners from misattributing vendored third-party code to the repository's copyright notice. |

## 2. Community & Governance Files

| File | Applicability | Normative Contract |
| :--- | :--- | :--- |
| `SECURITY.md` | Required on `public-oss` (`community_docs`: `standard` or `full`) | Plain-English overview, direct GitHub Private Vulnerability Reporting URL (`https://github.com/<owner>/<repo>/security/advisories/new`), in-scope vulnerability/soundness classes, explicit out-of-scope TCB assumptions, and release verification instructions ([`templates/SECURITY.md`](../../templates/SECURITY.md)). |
| `CODE_OF_CONDUCT.md` | Required on `public-oss` (`community_docs`: `standard` or `full`) | Contributor Covenant v2.1 referencing the repository's GitHub spaces, abuse reporting, and `SECURITY.md` separation. |
| `CONTRIBUTING.md` | Required on all code/schema repositories | Core invariants, exact local verification commands, PR/governance conventions, and a **Documentation SSOT Ownership Map** assigning every major file one distinct authority. |
| `.github/ISSUE_TEMPLATE/config.yml` | Required on `public-oss` (`community_docs`: `standard` or `full`) | Surfaces a prominent contact link to GitHub Private Vulnerability Reporting ([`templates/ISSUE_TEMPLATE-config.yml`](../../templates/ISSUE_TEMPLATE-config.yml)). |
| `CHANGELOG.md` | Required whenever `traits.semver_releases: true` | Keep a Changelog 1.1.0 + Semantic Versioning 2.0.0, updated atomically in the release-prep PR right before tagging `vX.Y.Z`. |
| `GOVERNANCE.md` & `SUPPORT.md` | Optional (`community_docs: full`) | Adds explicit escalation/decision governance and support/troubleshooting boundaries for high-adoption tools (`rbeauchamp/hard-to-vary`, `rbeauchamp/vandv`). |
| `AGENTS.md` / `rules/AGENTS.md` | Driven by `traits.root_agents_md` ([`02-profiles-and-exceptions.md`](02-profiles-and-exceptions.md)) | Repo-root `AGENTS.md` is required on `plugin_layout: none` non-profile repos, **forbidden** on root-`plugin.json` plugins (use `rules/AGENTS.md` without YAML frontmatter for always-on rules and `CONTRIBUTING.md` for repo guidance), and either `required` or `forbidden` on `nested-manifest` plugins. |

## 3. Accessible-First Layered Writing & README Structure

- **Warm plain-English opening (`UC-DOC-ACCESSIBLE`):** Every README, specification, ADR, issue, intent record, and owner-facing explanation opens with a warm, vivid, jargon-free plain-English overview explaining the human problem and solution before introducing internal module names, enum tokens, proofs, or file paths.
- **Canonical 5-section tool README (`DOC-README-5SEC`):** Applies to `binary-cli`, `source-lib`, and `plugin` repositories (while `research-mission` and `profile-docs` may use tailored editorial layouts):
  1. Title, badges, and 1–2 plain-English sentences.
  2. `## Overview` (concise plain-English value and key capabilities).
  3. `## Quick Install` (or `## Quick Adoption`) + `### Updating` subsection with verified copy-paste commands.
  4. `## Usage` (minimal real example).
  5. `## Learn More & License` (structured links to `INTENT.md`, docs, `CONTRIBUTING.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md`, `LICENSE`).
- **Dynamic release badges (`DOC-BADGE-DYNAMIC`):** Use dynamic Shields release badges (`https://img.shields.io/github/v/release/<owner>/<repo>`) instead of hardcoded static version badges (eliminating split-brain version-badge drift). Keep badge order consistent: `CI`, `Latest Release`, `OpenSSF Scorecard` (when enabled), `Lean 4` (for Lean repos), `License: MIT`, and optional `Plugin` surface badge.
- **Zero broken internal links & Cross-ADR audits:** Every relative Markdown link must resolve to a tracked file in the repository. Repositories with Architecture Decision Records (`docs/adr/` or `adr/`) perform a cross-ADR consistency audit whenever adding or superseding an ADR so retired assumptions never linger silently.

## 4. Visual, Diagram & Social Preview Accessibility

- **Accessible SVGs (`DOC-SVG-A11Y`):**
  - Every tracked `.svg` (diagrams and plugin logos alike) MUST include `<title>` with `role="img"` and `aria-labelledby` (plus `<desc>` on complex multi-node architecture diagrams).
  - Standardize plugin `assets/logo.svg` canvas size to `viewBox="0 0 128 128"`.
  - Keep inline diagram typography crisp and readable (`font-size >= 12` minimum for compact inline labels; `>= 18px` body/label readability scale on presentation cards and Social Previews).
- **Light & dark mode `<picture>` pairs (`DOC-PICTURE-THEME`):** Content diagrams embedded in Markdown MUST provide matched dark and light SVG variants wrapped in `<picture>` with `<source media="(prefers-color-scheme: dark)" ...>`, `<source media="(prefers-color-scheme: light)" ...>`, descriptive `alt` text, and explicit `width`/`height` attributes (exemplified by `rbeauchamp/acorn` and `rbeauchamp/regula`).
- **Custom GitHub Social Previews (`DOC-SOCIAL-PREVIEW`):** Every `public-oss` repository with `traits.custom_social_preview: true` (mandatory on all non-profile public repos) publishes a custom `1280x640` (`2:1`) high-contrast accessible Open Graph preview image (`usesCustomOpenGraphImage: true` in GitHub GraphQL) with legible `>= 18px` typography, clean safe margins, project tagline, and license footer.
