# 01 — Universal Core

## Plain-English Overview

Every managed repository—whether it is a formally verified library, a command-line tool, a plugin, a scientific research codebase, or a documentation standard—shares the same basic promises of trust, clarity, and safety. The **Universal Core** captures that common floor: signed commits, clean linear history, protected default branches with no backdoors, one plain-English contract describing why the project exists, honest pull-request accounting, least-privilege CI workflows, and zero leaked local or private details.

Because these rules protect integrity and security everywhere, they cannot be turned off as a block in [`.repo-standard.json`](../../schema/repo-standard.schema.json), and the highest-risk security rules cannot be waived by manifest exceptions.

## 1. Git, Signing, Merge & Issue Hygiene

| Rule ID | Normative Requirement | Waivable? |
| :--- | :--- | :---: |
| `UC-GIT-SIGN` | Enforce GPG/SSH commit signing (`commit.gpgsign = true` locally and `required_signatures` on the active `main` ruleset). | **No** |
| `UC-GIT-SQUASH` | Configure GitHub repository settings for squash-only merges (`allow_squash_merge: true`, `allow_merge_commit: false`, `allow_rebase_merge: false`, `delete_branch_on_merge: true`, `squash_merge_commit_title: "PR_TITLE"`, `squash_merge_commit_message: "BLANK"`, `allow_update_branch: true`, `web_commit_signoff_required: true`, `has_wiki: false`, `has_discussions: false`). | Yes (profile-bound only) |
| `UC-GIT-CONVENTIONAL` | Use Conventional Commits (`type(scope)!: summary`) for squash-merged pull request titles and Semantic Versioning (`vMAJOR.MINOR.PATCH`) for tagged releases. | Yes |
| `UC-HYGIENE-NO-LEAKS` | Keep tracked files, commits, PRs, and issues free of private repository identifiers, private collaborator handles, machine-local home directory paths, unredacted ULIDs, internal runtime tokens, secrets, and AI/assistant co-author commit trailers. | **No** |
| `UC-GITHUB-PROSE` | Write GitHub issue bodies, PR descriptions, review comments, and release notes with single-line paragraphs and single-line list items (no intra-paragraph hard line wraps), zero raw HTML tags outside fenced code blocks, one closing line per resolved issue (`Closes #N.`), and category labels (`bug`, `enhancement`, `documentation`, etc.; never `question` as a work category). | Yes |

## 2. Active `main` Branch Ruleset

Every repository with code, schemas, or workflows protects its default branch (`main`) through an active GitHub branch ruleset rather than legacy branch protection rules:

| Rule ID | Normative Requirement | Waivable? |
| :--- | :--- | :---: |
| `UC-RULESET-NO-BYPASS` | Maintain an active `target: branch` ruleset matching `~DEFAULT_BRANCH` with `bypass_actors: []` enforcing `deletion`, `non_fast_forward`, `required_linear_history`, `required_signatures`, squash-only `pull_request` (`dismiss_stale_reviews_on_push: true`, `required_review_thread_resolution: true`, `require_extra_approval_for_unattributed_changes: true`), and `required_status_checks` (`strict_required_status_checks_policy: true`, `do_not_enforce_on_create: false`) covering every authoritative PR verification job. | **No** |

Approval counts (`required_approving_review_count`), `require_last_push_approval`, `require_code_owner_review`, and `allow_auto_merge` are governed strictly by the `collaboration` profile axis in [`02-profiles-and-exceptions.md`](02-profiles-and-exceptions.md).

## 3. Root Contract, `CODEOWNERS` & Pull Request Accounting

| Rule ID | Normative Requirement | Waivable? |
| :--- | :--- | :---: |
| `UC-CONTRACT-UNIQUE` | Commit exactly one root contract matching the repository's `surface` (`MISSION.md` for `research-mission` such as `rbeauchamp/acorn`; `INTENT.md` for all other managed repositories; optional only for bare personal GitHub profile READMEs) containing a `## Radical Simplicity` section. `VISION.md` is retired and forbidden; `INTENT.md` and `MISSION.md` must never coexist. | Yes (`profile-docs` only) |
| `UC-CODEOWNERS-NO-PATH-LOCKS` | Commit a single-line wildcard `.github/CODEOWNERS` (`* @<owner>` on `autonomous`; `* @<owner> @<peer>` on `shared-pr-only`). Path-based human approval locks are forbidden; safety comes from deterministic gates, proofs, clean-room CI, and peer review. | **No** |
| `UC-PR-TEMPLATE` | Commit `.github/pull_request_template.md` mirroring the root contract 1-to-1 (`# Intent accounting` for `INTENT.md` or `# Mission accounting` for `MISSION.md`), followed by `# Decisions`, `# Accepted risk`, and `# Root cause (defect fixes only)` in that exact order. | Yes (`profile-docs` only) |

Canonical starter files live in [`templates/INTENT.md`](../../templates/INTENT.md), [`templates/MISSION.md`](../../templates/MISSION.md), and [`templates/pull_request_template.md`](../../templates/pull_request_template.md).

## 4. `vandv` Local Validation Gate (`UC-VANDV-V2`)

Every code-bearing or schema-governed repository commits a canonical v2 `.vandv.yaml` on `main` (see [`templates/vandv.yaml`](../../templates/vandv.yaml)):

- **Zero retired v1 keys:** Legacy keys (`commands.test`, `lint.covered_by_test`, `auto_fix.test`, `heavy_steps.test`) are forbidden.
- **Template & appendix wiring:** Set `pr.template: .github/pull_request_template.md` and `pr.appendix: minimal`.
- **Verification & lint ownership:** `commands.verify` executes the repository's authoritative deterministic verification gate; set `lint.covered_by_verify: true` when `commands.verify` already owns deterministic linting rather than adding a no-op `commands.lint`.
- **Non-vacuous `tests_as_evidence` (`VER-NO-VACUOUS-TEST-LIST`, non-waivable):** Whenever `verify.tests_as_evidence.policy: forbid` is declared, `list_command` MUST be an authentic, non-vacuous inventory command inspecting tracked source files (trivial no-ops such as `true`, `:`, or `exit 0` are forbidden fail-closed). When `policy: allow` is declared (`lean-core-tested-shell` or grandfathered test suites), omit `list_command`.
- **Fast-path honesty:** Optional `verify.no_surface_fast_path` may allowlist strictly non-executable documentation or pure specification modules already exhaustively checked by `commands.verify`; executing runtime code stays outside `allow_paths`.

## 5. Universal CI & Documentation Baseline

- **CI supply-chain floor (`UC-CI-PERMISSIONS-EMPTY`, `UC-CI-SHA-PIN`, `UC-CI-NO-PULL-REQUEST-TARGET`, `UC-CI-NO-DUP-PUSH-MAIN`, `UC-CI-NO-UNVERIFIED-PIPE`, `UC-CI-TIMEOUTS`):** Every workflow declares top-level `permissions: {}`, pins all external `uses:` to immutable 40-hex commit SHAs with `persist-credentials: false` on `actions/checkout`, avoids `pull_request_target`, avoids unverified remote shell-script piping, sets calibrated `timeout-minutes` on every non-caller job, and avoids duplicating PR checks on `push: main` (full details in [`03-github-ci-and-releases.md`](03-github-ci-and-releases.md)).
- **Issue routing & dependency updates:** Every managed repository with workflows includes `.github/workflows/auto-assign-issue.yml` (additive API assignment, zero third-party actions; [`templates/auto-assign-issue.yml`](../../templates/auto-assign-issue.yml)) and weekly grouped `.github/dependabot.yml` ([`templates/dependabot.yml`](../../templates/dependabot.yml)).
- **Accessible-first writing & retirement hygiene (`UC-DOC-ACCESSIBLE`):** Every repository document opens with warm, jargon-free plain English before technical layers, maintains zero broken internal links, and deletes or tracks obsolete code and proofs when features are superseded (full details in [`05-docs-community-and-accessibility.md`](05-docs-community-and-accessibility.md)).
