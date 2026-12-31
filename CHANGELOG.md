# Changelog

All notable changes to `rbeauchamp/repo-standard` are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- **Candidate Public SSOT Foundation (`v0.1.0` candidate, pending owner confirmation):**
  - Root governance and accessible-first documentation (`README.md`, `INTENT.md`, `LICENSE`, `SECURITY.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `AGENTS.md`, `CHANGELOG.md`).
  - Machine-readable JSON Schema Draft 2020-12 policy manifest specification (`schema/repo-standard.schema.json`) encoding the Universal Core, four orthogonal typed applicability profiles (`visibility`, `collaboration`, `verification`, `surface`), explicit operational traits, and bounded non-security exceptions, dogfooded in `.repo-standard.json` and validated by Tier-2 POSIX/jq `scripts/check-repo.sh` (zero Python).
  - Six layered normative specification documents (`docs/standard/01-universal-core.md` through `docs/standard/06-lean4-auditor-architecture.md`) covering universal governance, typed profiles, CI anti-waste and release supply-chain hardening, the 3-tier Lean 4 and verification standard, documentation/licensing/accessibility rules, and the Stage-2 pure Lean 4 auditor architecture (`RepoStandardCore`).
  - Canonical drop-in starter templates (`templates/`) for `INTENT.md`, `MISSION.md`, `SECURITY.md`, `pull_request_template.md`, `ISSUE_TEMPLATE-config.yml`, `dependabot.yml`, `auto-assign-issue.yml`, `vandv.yaml`, and `repo-standard.json` (indexed in `templates/README.md`).
  - Dogfooded `.vandv.yaml`, `.github/CODEOWNERS`, `.github/ISSUE_TEMPLATE/config.yml`, `.github/pull_request_template.md`, `.github/dependabot.yml`, `.github/workflows/auto-assign-issue.yml`, `.github/workflows/check.yml`, and `.github/workflows/scorecard.yml`.
