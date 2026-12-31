# 02 — Typed Applicability Profiles, Traits & Exceptions

## Plain-English Overview

Not every repository is the same kind of project. A public open-source command-line tool needs private vulnerability reporting, SLSA release attestations, and a Social Preview card; a private personal automation repository cannot even turn those features on under personal GitHub plans. A Lean 4 library with zero unit tests behaves differently from a hybrid tool like `rbeauchamp/vandv` whose pure Lean core is formally proved while its OS and SQLite shell runs black-box integration checks.

When standards ignore those real differences, people either pile up messy prose exceptions or live with permanently red audit scripts. `repo-standard` replaces ad-hoc exceptions with **four independent typed profile axes** plus explicit **operational traits** checked mechanically by [`schema/repo-standard.schema.json`](../../schema/repo-standard.schema.json).

## 1. The Four Orthogonal Profile Axes

Every managed repository declares its four profile values in root [`.repo-standard.json`](../../templates/repo-standard.json):

| Axis | Allowed Values | What It Governs | Public Exemplars |
| :--- | :--- | :--- | :--- |
| **`visibility`** | `public-oss`, `private-personal` | Public governance files, GitHub plan-gated security scanning (PVR, CodeQL, Secret Scanning, Scorecard, SLSA), topics, and Social Preview | `regula` (`public-oss`) |
| **`collaboration`** | `autonomous`, `shared-pr-only` | `CODEOWNERS` membership, `allow_auto_merge`, `required_approving_review_count`, `require_last_push_approval`, and `require_code_owner_review` | `acorn` (`autonomous`), `regula` (`shared-pr-only`) |
| **`verification`** | `lean-core-proved`, `lean-core-tested-shell`, `non-lean-grandfathered`, `declarative-only` *(strictly `profile-docs`)* | 3-tier Lean 4 enforcement, `.vandv.yaml` `tests_as_evidence.policy`, `regula`, `lean-no-comments`, `lean-intent`, and mandatory sunset plans | `hard-to-vary` (`lean-core-proved`), `vandv` (`lean-core-tested-shell`), `repo-standard` (`declarative-only`) |
| **`surface`** | `binary-cli`, `source-lib`, `plugin`, `research-mission`, `profile-docs` | Root contract (`INTENT.md` vs. `MISSION.md`), `AGENTS.md` vs. `plugin.json` rules, README structure, and release artifact requirements | `vandv` (`binary-cli`), `lean-intent` (`source-lib`), `arda` (`plugin`), `acorn` (`research-mission`), `repo-standard` (`profile-docs`) |

### Axis 1: `visibility` (`public-oss` | `private-personal`)

- **Live visibility parity (`VIS-PARITY`):** An auditor MUST compare declared `profile.visibility` against live GitHub `private` status **first**. If a manifest claims `public-oss` while GitHub reports `PRIVATE` (or vice versa), report a direct visibility-parity error rather than cascading false security alerts.
- **`public-oss`:** Requires `LICENSE` (MIT default), `SECURITY.md`, `CODE_OF_CONDUCT.md`, `CONTRIBUTING.md`, `.github/ISSUE_TEMPLATE/config.yml` (PVR contact link), Dependabot alerts and automated security fixes, Private Vulnerability Reporting, Secret Scanning with Push Protection, CodeQL default setup (`query_suite: "extended"`, ruleset `code_scanning: errors_and_warnings / all` where code or workflows exist), `immutable-releases: true`, custom `1280x640` Social Preview (`usesCustomOpenGraphImage: true`), and repository topics (`>= 3`) on non-profile repos.
- **`private-personal`:** Requires `CONTRIBUTING.md`, Dependabot vulnerability alerts, automated security fixes (`GET /automated-security-fixes`), `sha_pinning_required: true`, `allowed_actions: selected`, and `immutable-releases: true` (when `semver_releases: true`). Explicitly sets `openssf_scorecard: false`, `codeql_default_setup: false`, `custom_social_preview: false`, and `slsa_provenance: false` to match GitHub personal private-plan boundaries, and keeps `LICENSE`, `SECURITY.md`, and `CODE_OF_CONDUCT.md` optional.

### Axis 2: `collaboration` (`autonomous` | `shared-pr-only`)

- **`autonomous`:** `.github/CODEOWNERS` is `* @<owner>`; `allow_auto_merge: false`; `required_approving_review_count: 0`; `require_last_push_approval: false`; `require_code_owner_review: false` (enforced by schema so merges never deadlock). Safety relies on deterministic local `vandv` gates, Lean proofs, and clean-room hosted CI.
- **`shared-pr-only`:** `.github/CODEOWNERS` is `* @<owner> @<peer>` (still strictly 1 line with zero path locks); `allow_auto_merge: true` (PRs armed via `gh pr merge --auto --squash`); `required_approving_review_count >= 1`; `require_last_push_approval: true`; `require_code_owner_review: true` recommended (especially when `openssf_scorecard: true`, satisfying Scorecard's code-review check without creating path-based human locks because `*` covers every collaborator).

### Axis 3: `verification` (`lean-core-proved` | `lean-core-tested-shell` | `non-lean-grandfathered` | `declarative-only`)

- **`lean-core-proved`:** Sole Tier-1 Lean 4 codebase (`rbeauchamp/acorn`, `rbeauchamp/arda`, `rbeauchamp/regula`, `rbeauchamp/lean-intent`, `rbeauchamp/lean-no-comments`, `rbeauchamp/hard-to-vary`). Requires `tests_as_evidence_policy: forbid` with non-vacuous `list_command`, `regula_mode: in-tree | out-of-tree`, `lean_no_comments: true`, and proportionate `lean_intent_mode`.
- **`lean-core-tested-shell`:** Hybrid proved-core / tested-shell architecture (modeled cleanly on `rbeauchamp/vandv`). Pure `*Core` modules obey the identical Tier-1 Lean 4 proof bar (`regula`, `lean-no-comments`, isolated `specification/` `lean-intent`, zero unit tests inside `*Core`), while `.vandv.yaml` sets `tests_as_evidence_policy: allow` strictly for real OS/FFI/SQLite/Git/black-box CLI integration suites outside the pure core.
- **`non-lean-grandfathered`:** Explicit grandfathered non-Lean repository maintained for fixes until retired or migrated to Lean 4. Schema requires a non-empty `traits.sunset_plan` stating the migration target or retirement trigger (`regula_mode: none`, `lean_no_comments: false`, `lean_intent_mode: none`).
- **`declarative-only`:** Restricted strictly by schema `if`/`then` to `surface: profile-docs` repositories containing zero authored Tier-1 or Tier-3 general-purpose code (Markdown, SVGs, Draft 2020-12 JSON Schema, JSON/YAML manifests, and Tier-2 POSIX/jq workflow checks only, such as Stage-1 `repo-standard` and personal GitHub profile READMEs). Requires `tests_as_evidence_policy: forbid`.

### Axis 4: `surface` (`binary-cli` | `source-lib` | `plugin` | `research-mission` | `profile-docs`)

- **`binary-cli`:** Prebuilt multi-platform binaries (`darwin-arm64`, `linux-x86_64`), `SHA256SUMS.txt`, SemVer `v*` releases, `CHANGELOG.md`, verified-checksum install instructions, and mandatory `slsa_provenance: true` on `public-oss` releases (`rbeauchamp/vandv`, `rbeauchamp/lean-no-comments`).
- **`source-lib`:** Versioned source library (`rbeauchamp/regula`, and `rbeauchamp/lean-intent` which combines `surface: source-lib` with `traits.plugin_layout: root-manifest-skills-only`), `workflow_call`-gated SemVer releases, `CHANGELOG.md`, and 5-section README with pinned release-tag consumption snippet.
- **`plugin`:** Coding-agent plugin bundle validated strictly (`plugin.json`, `assets/logo.svg` with `viewBox="0 0 128 128"` and `<title>`). Root-manifest plugins (`plugin_layout: root-manifest-with-rules` or `root-manifest-skills-only`, e.g., `rbeauchamp/arda` and `rbeauchamp/hard-to-vary`, as well as skills-bearing source libraries such as `rbeauchamp/lean-intent`) enforce `root_agents_md: forbidden` (putting always-on rules in `rules/AGENTS.md` when needed and contributor guidance in `CONTRIBUTING.md`). Nested-manifest plugins (`plugin_layout: nested-manifest`, where `plugin.json` lives under a subdirectory) may declare either `root_agents_md: required` or `root_agents_md: forbidden` (for example, when a repo-root `AGENTS.md` is intentionally forbidden to prevent cross-context auto-loading), while `root_agents_md: optional` remains rejected.
- **`research-mission`:** Grand-challenge scientific research codebase (`rbeauchamp/acorn`). Uses `MISSION.md` + `# Mission accounting` (`- Mission properties:`, `- Failed mission property:`), allows editorial research README structure, and supports milestone source-tarball releases.
- **`profile-docs`:** Public engineering standard repositories (Stage-1 `rbeauchamp/repo-standard`) or GitHub profile README repositories. Schema enforces `verification: declarative-only` and restricts `universal_core.root_contract` to `INTENT.md` (for standards) or `none` (allowed only for bare personal profile READMEs), forbidding `MISSION.md` and code verification profiles.

## 2. Explicit Operational Traits & Reconciled Contradictions

Every cross-cutting contradiction observed across live repositories is eliminated structurally by `schema/repo-standard.schema.json`:

| Historical Contradiction | Structural Reconciliation in `repo-standard` |
| :--- | :--- |
| OpenSSF Scorecard (`ossf/scorecard-action@*`) clashed with `patterns_allowed: []`, while some repos slipped into `allowed_actions: all` | Closed `traits.actions_allowlist_mode` enum (`github-owned-only` iff `openssf_scorecard: false`; `github-owned-plus-scorecard` iff `openssf_scorecard: true`, always paired with `allowed_actions: selected` and `sha_pinning_required: true`). Unrestricted `allowed_actions: all` is unrepresentable. |
| `require_code_owner_review: false` clashed with Scorecard-hardened shared repos setting `true` | Coupled cleanly to `collaboration`: `false` on `autonomous`; recommended `true` on `shared-pr-only` paired with single-line wildcard `CODEOWNERS` (zero path locks). |
| Root `plugin.json` plugins broke strict plugin validation if root `AGENTS.md` existed, while nested-manifest plugins sometimes forbid repo-root `AGENTS.md` to prevent cross-context auto-loading | Driven by `traits.plugin_layout`: root-manifest plugins enforce `root_agents_md: forbidden`; nested-manifest plugins allow `root_agents_md` in `["required", "forbidden"]`; `plugin_layout: none` on non-`profile-docs` surfaces enforces `root_agents_md: required`. |
| `MISSION.md` vs. `INTENT.md` ambiguity | Driven by `surface`: `research-mission` requires `MISSION.md`; all other non-profile repos require `INTENT.md`; `VISION.md` is forbidden. |
| Private repos falsely flagged for missing PVR, CodeQL, Secret Scanning, Scorecard, or SLSA | Driven by `visibility: private-personal` + live `VIS-PARITY` pre-check; `traits.self_hosted_macos_runner: true` also enforces `slsa_provenance: false` cleanly. |
| Hybrid Lean core + OS/FFI integration tests (`vandv`) looked like an undocumented exception | First-class `verification: lean-core-tested-shell` profile preserving strict Tier-1 Lean core proofs while scoping `policy: allow` strictly outside `*Core`. |
| Vendored third-party libraries (e.g., SQLite amalgamation in `vandv`) lacked explicit notice rules | `traits.vendored_third_party: true` requires `THIRD_PARTY_NOTICES.md` plus cryptographic source-pin verification. |

## 3. Bounded Exceptions Policy

When a legitimate temporary gap cannot be expressed through a profile or trait, record it in `.repo-standard.json` under `"exceptions"`:

```json
{
  "exceptions": [
    {
      "rule_id": "DOC-README-5SEC",
      "rationale": "Custom multi-chapter specification layout with dedicated navigation table.",
      "retirement_trigger": "Next major documentation restructure.",
      "owner": "@rbeauchamp",
      "review_after": "2027-06-30"
    }
  ]
}
```

- **Mandatory fields:** Every exception MUST declare `rule_id`, a substantive `rationale` (`>= 12` characters), and a concrete `retirement_trigger` (`>= 8` characters).
- **Non-waivable floor:** The JSON Schema rejects exceptions targeting `UC-GIT-SIGN`, `UC-RULESET-NO-BYPASS`, `UC-CODEOWNERS-NO-PATH-LOCKS`, `UC-CI-PERMISSIONS-EMPTY`, `UC-CI-SHA-PIN`, `UC-CI-NO-PULL-REQUEST-TARGET`, `UC-CI-NO-UNVERIFIED-PIPE`, `UC-HYGIENE-NO-LEAKS`, or `VER-NO-VACUOUS-TEST-LIST`.
- **Expiration hygiene:** Any exception whose `retirement_trigger` has been met must be deleted in the same PR that closes the gap.
