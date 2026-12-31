# `repo-standard` — Project Intent

## Plain-English Overview

`rbeauchamp/repo-standard` is the single public source of truth for how software repositories under this engineering standard are governed, verified, built in CI, released, and documented. Its job is to replace scattered checklists, conflicting policy notes, and hardcoded audit scripts with one readable standard, one strict machine-readable schema, one set of drop-in templates, and—in Stage 2—one formally verified read-only auditor.

## Owner Contract (Implementation-Independent Properties)

Every version of `repo-standard`—whether pure declarative specification (Stage 1) or paired with a compiled Lean 4 drift auditor (Stage 2)—must uphold six top-level properties:

1. **Single authoritative source of truth:** Each governance, CI, verification, release, and documentation rule has exactly one normative home here (linking to specialized upstream standards such as `rbeauchamp/regula`'s `STANDARD.md` rather than duplicating them).
2. **Typed applicability without silent contradictions:** Real differences across visibility (`public-oss` vs. `private-personal`), collaboration (`autonomous` vs. `shared-pr-only`), verification (`lean-core-proved`, `lean-core-tested-shell`, `non-lean-grandfathered`, and zero-code `declarative-only`), and delivery surface (`binary-cli`, `source-lib`, `plugin`, `research-mission`, `profile-docs`) are modeled as closed, mutually consistent schema types rather than conflicting prose or ad-hoc per-repo overrides.
3. **Fail-closed, non-weakening security floor:** Non-waivable Universal Core security, commit-signing, supply-chain pinning, zero-path-lock `CODEOWNERS`, anti-leak, and non-vacuity guarantees are unrepresentable to disable through manifest exceptions.
4. **Zero private or machine-local leakage:** Because this repository is designed for public open-source publication under the MIT license, tracked files never reference private repositories, private collaborator handles, machine-local filesystem paths, internal runtime tokens, ULIDs, or sealed evaluation payloads.
5. **Measured CI discipline without weakening checks:** CI and release policies eliminate provably redundant compute (duplicate post-merge PR checks, unfiltered cache rebuilds, unnecessary docs-only cross-platform builds) while preserving full verification integrity on every code-affecting change.
6. **Self-dogfooding & accessible-first clarity:** This repository satisfies every rule of its own standard (`.repo-standard.json`, `.vandv.yaml`, zero Tier-3 languages via Tier-2 POSIX/jq `scripts/check-repo.sh`, workflows, templates, and documentation) and opens every document in warm, jargon-free plain English before layering into technical detail.

## Radical Simplicity

An engineering standard, schema, template, or auditor is not complete merely because it covers every edge case; it is complete only when nothing left can be removed without losing required capability, clarity, or guarantees.

- **Single authoritative mechanism:** Every policy rule, profile axis, and starter template has one authoritative owner and spelling—no parallel checklists, overlapping boolean flags, duplicate rule tables, or competing scripts.
- **Deterministic boundaries over prose guesswork:** Whenever a cross-axis invariant can be enforced by closed JSON Schema enums, `if`/`then` constraints, or Lean 4 types and proofs, enforce it mechanically rather than relying on prose warnings.
- **Subtraction over layering:** When a typed profile or unified template replaces older ad-hoc scripts or retired rules, remove the obsolete mechanism cleanly; every unavoidable exception must declare a concrete `rationale` and measurable `retirement_trigger`.
- **Minimal justified surface area:** Every schema property, operational trait, workflow job, and required governance file must earn its ongoing cognitive and maintenance cost against the simplest sound alternative.
- **Non-weakening boundaries:** Radical simplicity never removes trust boundaries, cryptographic verification, supply-chain pinning, formal proofs, or fail-closed leak checks.

## Honest Attribution & Confirmation Status

In strict adherence to honest attribution, this candidate repository **never** invents or paraphrases human owner quotes. Every policy choice is labeled by its actual provenance:

- **Grounded in existing published public repositories and confirmed standing practices (observed on public `rbeauchamp/*` repositories):**
  - The 3-tier Lean 4 general-purpose language boundary, 5-rung invariant hierarchy, `rbeauchamp/regula` + `rbeauchamp/lean-no-comments` + `rbeauchamp/lean-intent` verification stack, and isolated `specification/` sub-package layout (`acorn`, `arda`, `regula`, `lean-intent`, `lean-no-comments`, `hard-to-vary`, `vandv`).
  - `vandv` v2 gating (`.vandv.yaml`, `pr.appendix: minimal`, non-vacuous `list_command` under `policy: forbid`), root contract uniqueness (`INTENT.md` vs. `MISSION.md` in `acorn`, zero `VISION.md`), single-line wildcard `.github/CODEOWNERS`, Contributor Covenant v2.1, MIT default license, and accessible-first layered writing.
  - Supply-chain workflow hardening: `permissions: {}`, 40-hex SHA pinning, `persist-credentials: false`, zero `pull_request_target`, SHA-256-verified tool installs, `auto-assign-issue.yml` additive API assignment, signed SemVer `v*` tags, `immutable-releases`, and SLSA provenance (`actions/attest-build-provenance`).
- **Agent-derived reconciliations (*proposed / pending owner confirmation*):**
  - Modeling `repo-standard` with standard JSON policy manifests (`.repo-standard.json`, matching `plugin.json`, `.no-comments.json`, and `.regula-allow.json` so Stage-1 validation requires zero Tier-3 languages and runs via Tier-2 POSIX `sh` + `jq` + `awk` in `scripts/check-repo.sh`) and four orthogonal typed profile axes (`visibility`, `collaboration`, `verification`, `surface`), including the first-class `lean-core-tested-shell` verification profile (modeling hybrid proved-core/tested-shell CLIs such as `vandv`) and zero-code `declarative-only` (restricted strictly to `profile-docs` repositories such as Stage-1 `repo-standard` and GitHub profile READMEs).
  - Reconciling OpenSSF Scorecard with GitHub Actions allowlists via the closed `actions_allowlist_mode` enum (`github-owned-only` vs. `github-owned-plus-scorecard` paired with `sha_pinning_required: true`) and reconciling `require_code_owner_review` by `collaboration` axis (`false` on `autonomous`, recommended `true` on `shared-pr-only` with single-line wildcard `CODEOWNERS`).
  - Standardizing one canonical MIT copyright holder line (`Copyright (c) <year> Richard Beauchamp`), requiring `THIRD_PARTY_NOTICES.md` whenever `traits.vendored_third_party: true`, requiring dynamic Shields release badges, tightening PR-only CI anti-waste rules (Class A/B/C), standardizing CodeQL `extended` + `errors_and_warnings` / `all` across public code repos, and proposing the Stage-2 pure Lean 4 `RepoStandardCore` auditor architecture in [`docs/standard/06-lean4-auditor-architecture.md`](docs/standard/06-lean4-auditor-architecture.md).

All proposed reconciliations above remain explicitly **pending owner confirmation** prior to public repository creation and `v1.0.0` publication.
