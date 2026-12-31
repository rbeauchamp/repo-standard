# 03 — GitHub Actions, CI Anti-Waste & Release Supply Chain

## Plain-English Overview

Continuous integration and release automation have two jobs that reinforce each other: **keep supply-chain trust airtight** and **never burn compute repeating work that has already been proved**. Every external action runs from an immutable commit hash with minimal permissions, every release artifact is built from a verified signed tag on `main`, and workflows avoid three concrete classes of CI waste measured across real repositories: duplicate post-merge PR reruns, unfiltered cache rebuilds on docs commits, and heavy cross-platform compiler runs on documentation-only pull requests.

## 1. GitHub Actions Supply-Chain Baseline

| Rule ID | Normative Requirement |
| :--- | :--- |
| `UC-CI-PERMISSIONS-EMPTY` | Declare top-level `permissions: {}` on **every** workflow file. Grant least-privilege scopes (`contents: read`, `issues: write`, `id-token: write`, `attestations: write`, or `contents: write` on publish jobs only) strictly at the job level. Set repository Actions policy `default_workflow_permissions: "read"` and `can_approve_pull_request_reviews: false`. |
| `UC-CI-SHA-PIN` | Pin every non-local `uses:` action to an immutable 40-hex commit SHA accompanied by a version comment (for example, `actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1`). Set `persist-credentials: false` on every `actions/checkout` step. Enable server-side `sha_pinning_required: true` in GitHub Actions repository settings. |
| `UC-CI-NO-PULL-REQUEST-TARGET` | Never use `pull_request_target`. Validate pull requests exclusively via `pull_request` (optionally paired with `workflow_call` and `workflow_dispatch`). |
| `CI-ACTIONS-ALLOWLIST` | Set GitHub Actions `allowed_actions: "selected"`, `github_owned_allowed: true`, `verified_allowed: false`. Set `patterns_allowed: ["ossf/scorecard-action@*"]` **if and only if** `traits.openssf_scorecard: true` (and `[]` otherwise). Never leave a managed repository on `allowed_actions: "all"`. |
| `UC-CI-NO-UNVERIFIED-PIPE` | Never download and pipe a mutable remote script directly into a shell interpreter in CI workflows or primary user installation documentation. Verify every downloaded toolchain or binary (Lean, `elan`, `no-comments`, `actionlint`, `shellcheck`, `zizmor`) against a pinned SHA-256 digest (`sha256sum --check --strict` on Linux; `shasum -a 256 -c -` on macOS). |
| `CI-WORKFLOW-LINT` | On `public-oss` code and schema repositories, include `lint-workflows` (SHA-256-pinned `actionlint` + `shellcheck` + `zizmor --no-online-audits`) and `dependency-review` (`actions/dependency-review-action@bbc44d14a204704ccc493733616cd1e93a0321ec # v5.0.1`, `pull_request` only) as required status checks. |
| `CI-DEPENDABOT` | Maintain `.github/dependabot.yml` with weekly grouped `github-actions` minor/patch version updates (`cooldown.default-days: 7`; note that GitHub does not generate Dependabot security updates for SHA-pinned GitHub Actions, so review advisories and weekly updates promptly) plus any native package ecosystems present ([`templates/dependabot.yml`](../../templates/dependabot.yml)). Omit the retired `reviewers:` key (removed by GitHub on 2025-08-08) and rely on `.github/CODEOWNERS` for pull request reviewer assignment. |
| `CI-AUTO-ASSIGN` | Include `.github/workflows/auto-assign-issue.yml` (`issues: [opened]`, top-level `permissions: {}`, job `issues: write`, `timeout-minutes: 5`, zero third-party actions, `assignees[0] == null` guard, additive `POST /repos/{owner}/{repo}/issues/{issue_number}/assignees`; [`templates/auto-assign-issue.yml`](../../templates/auto-assign-issue.yml)). |

## 2. CI Anti-Waste Rules (Eliminating Class A, B & C Redundancy)

Empirical audits across active Lean and tooling repositories identified three recurring sources of wasted hosted Linux and macOS runner minutes. Every workflow must prevent all three **without weakening verification**:

### Class A — Zero Duplicate `push: main` PR-Check Reruns (`UC-CI-NO-DUP-PUSH-MAIN`)

- Whenever a repository enforces `strict_required_status_checks_policy: true` on `main` (which is universal under [`01-universal-core.md`](01-universal-core.md)), every merged squash commit was already verified on the exact up-to-date base immediately before merge.
- **Rule:** PR verification workflows (`ci.yml`, `gate.yml`, `verify.yml`, `check.yml`) MUST trigger on `pull_request` (plus optional `workflow_call` and `workflow_dispatch`) and MUST NOT include `push: branches: [main]`.
- Keep `push: branches: [main]` strictly for post-merge publishing workflows (such as OpenSSF Scorecard, CodeQL default setup, or path-filtered CI cache publishers). Always enable `strict_required_status_checks_policy: true` on `main` *before* removing `push: main`.

### Class B — Path-Filtered, Deduplicated Package & Cache Publishers (`CI-NO-DUP-PUBLISH`)

- Workflows that publish reusable CI caches or prebuilt dependency packages on `push: main` MUST filter strictly to build-affecting inputs (`paths:` covering toolchains, manifests, build scripts, and source trees) or short-circuit immediately when the input content digest is already published.
- Never trigger both a `push: main` package publisher and a `push: tags: [v*]` release workflow to rebuild identical artifacts for the exact same commit SHA seconds apart.

### Class C — Safe Docs-Only Fast Paths & Private Runner Discipline (`CI-DOCS-FAST-PATH`)

- On heavy cross-platform repositories (especially repositories running `macos-latest` Lean builds), separate lightweight hygiene/lint checks from heavy compiled verification or implement a fail-closed changed-path classifier that skips unchanged compiled builds strictly when every changed file in `merge-base..HEAD` is non-executable documentation or governance prose (`README.md`, `CHANGELOG.md`, `docs/**`, `.github/pull_request_template.md`, etc.). Fail closed (run full verification) whenever any code, build manifest, pin file, workflow, or specification changes, or when base diff calculation fails.
- **Private macOS billing discipline:** On `visibility: private-personal` repositories where hosted `macos-latest` runners incur a 10x billing multiplier, set `traits.self_hosted_macos_runner: true` and route macOS jobs to ephemeral self-hosted runners (keeping hosted Linux runners for lightweight checks).

## 3. Timeouts, Observability & Budgets (`UC-CI-TIMEOUTS`)

- **Mandatory job timeouts:** Every non-caller workflow job MUST declare calibrated `timeout-minutes` (reusable `workflow_call` caller jobs inherit the callee's timeouts). Heavy build/verify steps (`>= 10` minutes) also declare step-level `timeout-minutes`.
- **Observability on heavy pipelines:** Repositories with `traits.ci_heavy_budget_minutes >= 10` emit a per-phase duration table to `$GITHUB_STEP_SUMMARY` and emit `::warning::` budget alerts whenever a phase exceeds its target headroom—never skipping, narrowing, or loosening verification to hit a timer.
- **Concurrency hygiene:** Set `concurrency:` with `cancel-in-progress: ${{ github.event_name == 'pull_request' }}` on PR workflows and `cancel-in-progress: false` on release, Scorecard, and issue-assignment workflows.

## 4. SemVer Release Pipeline, Immutable Links & SLSA Provenance

Whenever `traits.semver_releases: true`, enforce the complete release supply-chain contract:

1. **Active `release-tags` ruleset + `immutable-releases`:** Protect `refs/tags/v*` (`target: tag`, `enforcement: active`, `bypass_actors: []`) with `deletion`, `update`, `non_fast_forward`, and `required_signatures`, and enable repository `immutable-releases: true` (`GET /repos/{owner}/{repo}/immutable-releases`).
2. **Release workflow (`release.yml`) hardening:**
   - Trigger on `push.tags: ["v*"]` with top-level `permissions: {}` and concurrency `cancel-in-progress: false`.
   - Enforce strict SemVer tag syntax (`^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$`) matching tracked manifests (`plugin.json`, CLI version constants) and `CHANGELOG.md` updated atomically in the preceding release-prep PR.
   - Verify full `origin/main` ancestry (`git merge-base --is-ancestor HEAD origin/main`).
   - Verify the annotated tag signature explicitly through the GitHub Git Tags API (`.verification.verified == true` and `.object.sha == GITHUB_SHA`), never relying solely on local git config or implicit ruleset assumptions.
   - Run full verification via `workflow_call` (or identical pinned multi-platform build + lint + spec verification) prior to publishing.
   - Strip macOS metadata (`COPYFILE_DISABLE=1`, reject AppleDouble `._*` entries), verify archive entry lists fail-closed, and publish `SHA256SUMS.txt` verified via `sha256sum -c`.
   - Publish via `gh release create "$TAG" ... --verify-tag` with `contents: write` scoped strictly to the publish job.
3. **SLSA Build Provenance (`traits.slsa_provenance: true`):** Required on all `public-oss` artifact-publishing releases (`binary-cli`, `plugin` with binaries, or `source-lib` tarballs). Emit provenance via `actions/attest-build-provenance@4d101475d8b20a2381f78447822ac1eab6504dd8 # v4.2.2` with job permissions `id-token: write` and `attestations: write`, and instruct users to verify with `gh attestation verify` pinning `--signer-workflow`, `--source-ref "refs/tags/v<version>"`, `--hostname github.com`, and `--deny-self-hosted-runners`.
4. **Private self-hosted binary distribution (`self_hosted_macos_runner: true`):** Because unauthenticated release URLs return HTTP 404 on private repositories and `--deny-self-hosted-runners` does not apply to self-hosted runners, private plugins bundle `scripts/release-checksums.txt` inside the signed-tag release archive and download binaries through authenticated `gh release download` verified strictly against the pinned SHA-256 digest.
5. **Immutable release-note links (`CI-RELEASE-IMMUTABLE-LINKS`):** Every file link in generated or handwritten release notes MUST reference the immutable tag tree (`https://github.com/<owner>/<repo>/blob/<tag>/...`), never a mutable branch (`blob/main/...`), so historical release notes remain permanently accurate.
6. **Safe installation UX (`binary-cli`):** Primary install instructions in `README.md` MUST download a pinned release archive, verify `SHA256SUMS.txt`, and run `gh attestation verify` (on SLSA-enabled public repos)—never directing users to pipe a script fetched from mutable `main` into a shell interpreter.
