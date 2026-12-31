# 06 — Stage-2 Pure Lean 4 Drift Auditor Architecture (`RepoStandardCore`)

## Plain-English Overview

A written standard only prevents drift if a fast, trustworthy tool checks every repository against it automatically. Today, Stage 1 of `rbeauchamp/repo-standard` ships the normative chapters, the Draft 2020-12 JSON Schema, canonical starter templates, and the Tier-2 POSIX/jq validator (`scripts/check-repo.sh`, zero Python). Stage 2 upgrades `repo-standard` into a **Tier-1 formally verified Lean 4 drift auditor** (`repo-standard audit`) that reads `.repo-standard.json`, inspects local tracked files and read-only GitHub API snapshots, and emits exact, machine-proved compliance verdicts in milliseconds.

When Stage 2 lands, `rbeauchamp/repo-standard` itself promotes from `verification: declarative-only` + `surface: profile-docs` to `verification: lean-core-proved` + `surface: binary-cli`—fully dogfooding its own Tier-1 Lean 4 standard.

## 1. Architectural Separation (Pure Core / Dumb Shell)

Following [`04-lean4-and-verification.md`](04-lean4-and-verification.md) and proven blueprints in `rbeauchamp/arda`, `rbeauchamp/hard-to-vary`, `rbeauchamp/regula`, and `rbeauchamp/vandv`, the auditor splits cleanly into three isolated packages:

```text
RepoStandardCore  (claimed by Regula defaultTargets; pure Lean 4, zero IO, zero `import Lean`)
   ├── RepoStandard/Types.lean          -- Closed ADTs mirroring schema/repo-standard.schema.json
   ├── RepoStandard/ManifestParse.lean  -- Total fail-closed strict RFC 8259 JSON parser + cross-axis admission
   ├── RepoStandard/WorkflowScan.lean   -- Pure workflow line/structure scanner (permissions, SHA pins, timeouts, push: main)
   ├── RepoStandard/LinkScan.lean       -- Pure Markdown fence-aware internal link & leak scanner
   ├── RepoStandard/ReleaseDrift.lean   -- Pure SemVer tag vs. manifest version & aging drift evaluator
   ├── RepoStandard/Rules.lean          -- Independent rule registry + live-visibility-parity precedence
   └── RepoStandard/Report.lean         -- Closed AuditReport ADT (`pass` | `fail first rest` | `incomplete why`)

RepoStandardCLI   (unclaimed thin IO shell; zero `import Lean`; itemized in TCB)
   ├── RepoStandard/GitHubSnapshot.lean -- Read-only `gh api` JSON collector into `ObservedGitHubState`
   ├── RepoStandard/LocalSnapshot.lean  -- Read-only `git ls-files` + bounded file reader (`O_NOFOLLOW`)
   └── RepoStandard/Main.lean           -- CLI entrypoint (`audit`, `check-manifest`, `release-drift`, `--json`, `--version`)

specification/    (isolated `lean-intent` v0.9.0 sub-package — Option A1, zero runtime weight)
   └── RepoStandardSpecification/       -- `O2–O5`, `Degenerate`, `Cone`, bidirectional `rule_exact`, `spec-check`
```

### Runtime Binary & Performance Target

- **Zero `import Lean`:** Links strictly `Init`/`Std` (plus at most `~100` LOC thin `0%`-domain-logic C FFI if `O_NOFOLLOW`/`lstat` file admission is needed outside `git ls-files`), keeping the compiled binary `< 3 MiB` uncompressed (`< 1.8 MiB` `.tar.gz`) with `~3.5 ms` cold startup across `darwin-arm64` and `linux-x86_64`.
- **100% Read-Only:** Never mutates repositories, worktrees, GitHub settings, issues, or pull requests.

## 2. Closed Data Model (`RepoStandard.Types`)

Every JSON Schema enum and cross-axis rule maps 1-to-1 to closed Lean `inductive` types so impossible combinations are unrepresentable after manifest admission:

- `Visibility`: `publicOss | privatePersonal`
- `Collaboration`: `autonomous | sharedPrOnly`
- `Verification`: `leanCoreProved | leanCoreTestedShell | nonLeanGrandfathered | declarativeOnly`
- `Surface`: `binaryCli | sourceLib | plugin | researchMission | profileDocs`
- `ActionsAllowlistMode`: `githubOwnedOnly | githubOwnedPlusScorecard` (unrestricted `all` is unrepresentable!)
- `RuleId`: Closed sum type covering all `UC-*`, `VIS-*`, `COL-*`, `VER-*`, `SUR-*`, `CI-*`, `DOC-*` checks, paired with `RuleId.waivable : RuleId → Bool` so non-waivable security rules cannot appear inside `AdmittedException`.
- `AdmittedPolicy`: Proof-bearing structure produced by `Manifest.admit : RawManifest → Except AdmissionError AdmittedPolicy`, bundling cross-axis consistency proofs (e.g., `privatePersonal` implies `openssfScorecard = false`, `autonomous` implies `allowAutoMerge = false ∧ requireCodeOwnerReview = false`, `rootPluginLayout` implies `rootAgentsMd = .forbidden`).

## 3. Core Formal Guarantees (Proved in `specification/`)

Every rule in `RepoStandardCore` must satisfy the exactness and non-vacuity discipline from `rbeauchamp/regula` and `rbeauchamp/lean-intent`:

1. **Manifest admission soundness & completeness (`admit_ok_iff`):** `Manifest.admit raw = .ok policy` if and only if `raw` satisfies every closed-schema and cross-axis predicate mirroring `schema/repo-standard.schema.json` (zero duplicate keys, zero unknown keys, zero non-waivable security exceptions).
2. **Live-visibility-parity precedence (`visibility_drift_short_circuits_plan_checks`):** When `ObservedGitHubState.isPrivate` disagrees with `policy.profile.visibility`, `evaluate` emits `VIS-PARITY` directly and never emits cascading false-positive PVR/CodeQL/Scorecard/Social-Preview findings.
3. **Per-rule bidirectional exactness (`rule_exact`):** Every registered rule (`UC-CI-PERMISSIONS-EMPTY`, `UC-CI-SHA-PIN`, `UC-CI-NO-DUP-PUSH-MAIN`, `UC-CI-TIMEOUTS`, `VER-NO-VACUOUS-TEST-LIST`, `CI-ACTIONS-ALLOWLIST`, `DOC-THIRD-PARTY-NOTICES`, etc.) carries a two-way equivalence theorem linking its executing check function to an independent predicate, plus non-vacuity witnesses (`Witnessed`) refuting always-pass and always-fail checkers.
4. **Report verdict exactness (`report_pass_iff`, `exitCode_eq_zero_iff`):** `evaluate` returns `AuditReport.pass` (exit `0`) if and only if zero active (non-exempted) rules report findings; any finding returns `AuditReport.fail first rest` (exit `1`); malformed input or unreadable API responses fail closed with `AuditReport.incomplete why` (exit `2`).
5. **Release-drift exactness (`release_drift_exact`):** Detects SemVer tag vs. manifest version mismatch and unreleased `feat`/`fix` commit aging deterministically from pure Git commit/tag snapshots, replacing legacy standalone release-drift scripts cleanly.
6. **Zero-comment & Regula verification:** `Regula` (`v0.20.1`, `standard-logical`) passes over both `RepoStandardCore` and `RepoStandardSpecification`, and `lean-no-comments` (`v0.7.1`) holds at `0` comments from commit 1.

## 4. Trusted Computing Base (TCB) Accounting

| Component | Inside TCB? | Trust Boundary & Mitigation |
| :--- | :---: | :--- |
| Lean 4 kernel (`v4.37.1`), standard axioms (`propext`, `Quot.sound`, `Classical.choice`), C compiler/linker | Yes | Standard Lean 4 verification base; Regula replays the entire claim cone into an empty kernel. |
| `RepoStandardCLI` (`git` / `gh api` read-only collectors + JSON framing) | Yes | Straight-line data collection with zero policy branching; audited for `.safe` + standard axioms via `spec-check` and qualified by sandbox refusal runs. |
| GitHub REST & GraphQL API truthfulness | Yes | Explicit `[API-unobservable]` (`403`/`404`) handling preserves honest reporting without guessing. |
| `RepoStandardCore` decision logic, parsers, scanners, and rule registry | **No (Proved)** | Formally specified in isolated `specification/` and proved exact against `RepoStandardCore`. |

## 5. Phased Delivery Plan

1. **Stage 1 (Current):** Publish the declarative SSOT (`docs/standard/`, `schema/repo-standard.schema.json`, `templates/`, `scripts/check-repo.sh`, `.github/workflows/check.yml`) and adopt `.repo-standard.json` across active repositories.
2. **Stage 2a (Local & Workflow Auditor):** Implement `RepoStandardCore` + `RepoStandardCLI` for offline local tree, manifest, workflow, link, leak, and release-drift auditing (`repo-standard audit --local`), replacing the Stage-1 Tier-2 POSIX/jq validator (`scripts/check-repo.sh`) with the compiled native binary.
3. **Stage 2b (Live GitHub Parity):** Add read-only `gh api` snapshot collection (`repo-standard audit --github`) covering repository settings, `main` and `release-tags` rulesets, `sha_pinning_required`, `immutable-releases`, CodeQL `query_suite`, GraphQL Social Previews, topics, and CI-waste telemetry—retiring legacy hardcoded portfolio audit scripts completely.
