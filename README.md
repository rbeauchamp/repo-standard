# Repository Engineering Standard (`repo-standard`)

[![Check](https://github.com/rbeauchamp/repo-standard/actions/workflows/check.yml/badge.svg)](https://github.com/rbeauchamp/repo-standard/actions/workflows/check.yml) [![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/rbeauchamp/repo-standard/badge)](https://scorecard.dev/viewer/?uri=github.com/rbeauchamp/repo-standard) [![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

Every software repository makes dozens of quiet engineering choices: how commits are signed, how pull requests are checked, how releases are built, what proves the code works, and how newcomers find their way around. When those expectations live only in scattered notes or copy-pasted scripts, repositories slowly drift apart, CI wastes compute repeating identical builds, and security rules collide with one another. `repo-standard` is one public, readable, machine-checkable single source of truth for repository governance, verification, CI supply-chain safety, and accessible documentation.

## Overview

Instead of forcing every project into a single rigid mold—or burying real differences under ad-hoc exceptions—`repo-standard` splits repository policy into two clean layers: a small non-negotiable **Universal Core** shared everywhere, and **four orthogonal typed profiles** plus explicit operational traits encoded in [`schema/repo-standard.schema.json`](schema/repo-standard.schema.json).

- **Universal Core ([`01-universal-core.md`](docs/standard/01-universal-core.md)):** Signed commits, linear squash-only history, active `main` rulesets with zero bypass actors, one clear root contract (`INTENT.md` or `MISSION.md`), single-line wildcard `CODEOWNERS` with zero path locks, v2 `vandv` gating, least-privilege SHA-pinned workflows, plain-English-first writing, and zero leak hygiene.
- **Four Orthogonal Typed Profiles ([`02-profiles-and-exceptions.md`](docs/standard/02-profiles-and-exceptions.md)):** Every repository declares four independent choices in `.repo-standard.json`:
  - **`visibility`:** `public-oss` or `private-personal` (respecting real GitHub plan boundaries and verifying live visibility parity first).
  - **`collaboration`:** `autonomous` or `shared-pr-only` (explicitly resolving auto-merge and code-owner review rules).
  - **`verification`:** `lean-core-proved`, `lean-core-tested-shell`, or `non-lean-grandfathered` (plus `declarative-only` strictly for zero-code documentation or profile repositories).
  - **`surface`:** `binary-cli`, `source-lib`, `plugin`, `research-mission`, or `profile-docs`.
- **CI Anti-Waste & Release Hardening ([`03-github-ci-and-releases.md`](docs/standard/03-github-ci-and-releases.md)):** Eliminates duplicate `push: main` PR-check runs, unfiltered cache rebuilds, and redundant docs-only macOS builds while enforcing top-level `permissions: {}`, 40-hex SHA pinning, signed tag ancestry checks, immutable `blob/<tag>/` release links, and SLSA provenance.
- **Lean 4 & Formal Verification ([`04-lean4-and-verification.md`](docs/standard/04-lean4-and-verification.md)):** Defines the 3-tier Lean 4 boundary, 5-rung invariant hierarchy, `regula` + `lean-no-comments` + `lean-intent` toolset, proof economy, non-vacuity dual, and runtime performance discipline.
- **Docs, Licensing & Accessibility ([`05-docs-community-and-accessibility.md`](docs/standard/05-docs-community-and-accessibility.md)):** Standardizes canonical MIT copyright notices, `THIRD_PARTY_NOTICES.md` for vendored code, plain-English-first layered writing, accessible SVGs, light/dark diagrams, and `1280x640` Social Previews.
- **Machine-Verified Auditor Roadmap ([`06-lean4-auditor-architecture.md`](docs/standard/06-lean4-auditor-architecture.md)):** Specifies the Stage-2 pure Lean 4 `RepoStandardCore` drift auditor so the standard itself compiles into a fast, formally proved native CLI.

## Quick Adoption

Copy the canonical manifest and governance templates from [`templates/`](templates/README.md) into the root of your repository, declare your four profile axes in `.repo-standard.json`, and configure the matching GitHub branch and tag rulesets:

```sh
cp templates/repo-standard.json .repo-standard.json
cp templates/INTENT.md INTENT.md
cp templates/SECURITY.md SECURITY.md
cp templates/vandv.yaml .vandv.yaml
mkdir -p .github/ISSUE_TEMPLATE .github/workflows
cp templates/pull_request_template.md .github/pull_request_template.md
cp templates/ISSUE_TEMPLATE-config.yml .github/ISSUE_TEMPLATE/config.yml
cp templates/dependabot.yml .github/dependabot.yml
cp templates/auto-assign-issue.yml .github/workflows/auto-assign-issue.yml
```

Replace placeholder `"example-org/example-repo"` and `<owner>/<repo>` fields in each copied template, then validate `.repo-standard.json` against [`schema/repo-standard.schema.json`](schema/repo-standard.schema.json) via `sh scripts/check-repo.sh --check-manifest .repo-standard.json`. For grand-challenge research repositories (`surface: research-mission`), copy [`templates/MISSION.md`](templates/MISSION.md) instead of `INTENT.md`.

### Updating

Pin `standard_version` in your repository's `.repo-standard.json` to the version recorded in [`CHANGELOG.md`](CHANGELOG.md) (a dynamic Shields release badge activates once SemVer releases begin at `v0.1.0`). When upgrading to a newer version of `repo-standard`:

1. Review the delta in [`CHANGELOG.md`](CHANGELOG.md) for any new schema traits, workflow pin updates, or retired exceptions.
2. Update `standard_version` and any changed `traits` in `.repo-standard.json`, re-validating against `schema/repo-standard.schema.json`.
3. Sync any updated starter templates (`.github/workflows/auto-assign-issue.yml`, `.github/dependabot.yml`, `.github/pull_request_template.md`) in a single reviewed pull request.

## Learn More & License

- Project intent, owner contract, Radical Simplicity, and attribution status: [`INTENT.md`](INTENT.md)
- Machine-readable Draft 2020-12 policy schema & dogfooded manifest: [`schema/repo-standard.schema.json`](schema/repo-standard.schema.json) · [`.repo-standard.json`](.repo-standard.json)
- Normative standard chapters: [`01-universal-core.md`](docs/standard/01-universal-core.md) · [`02-profiles-and-exceptions.md`](docs/standard/02-profiles-and-exceptions.md) · [`03-github-ci-and-releases.md`](docs/standard/03-github-ci-and-releases.md) · [`04-lean4-and-verification.md`](docs/standard/04-lean4-and-verification.md) · [`05-docs-community-and-accessibility.md`](docs/standard/05-docs-community-and-accessibility.md) · [`06-lean4-auditor-architecture.md`](docs/standard/06-lean4-auditor-architecture.md)
- Canonical drop-in starter templates: [`templates/`](templates/README.md)
- Contributing, validation commands, and documentation ownership: [`CONTRIBUTING.md`](CONTRIBUTING.md) · [`AGENTS.md`](AGENTS.md)
- Security, conduct & changelog: [`SECURITY.md`](SECURITY.md) · [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md) · [`CHANGELOG.md`](CHANGELOG.md)
- Licensed under the [MIT License](LICENSE).
