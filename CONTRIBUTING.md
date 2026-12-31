# Contributing to `repo-standard`

## Plain-English Overview

`rbeauchamp/repo-standard` defines the shared engineering baseline that participating repositories adopt and audit against. Because mistakes here ripple across every adopting project, this repository dogfoods its own rules strictly: every schema edit, normative chapter, workflow, and starter template must stay internally consistent, leak-free, and machine-validated before merging.

## Core Invariants to Preserve

1. **Zero private or local leaks:** Never reference private repositories, private collaborator handles, machine-local filesystem paths, ULIDs, internal runtime tokens, secrets, or AI co-author commit trailers anywhere in tracked files, commits, issues, or PRs.
2. **Schema-enforced consistency:** Keep `.repo-standard.json` and `templates/repo-standard.json` valid against `schema/repo-standard.schema.json`, and keep `scripts/check-repo.sh` at 1-to-1 parity with every schema constraint (with zero Python or Tier-3 code in the repository). Whenever you add a new profile rule or trait, encode its valid combinations in the JSON Schema so contradictory configurations fail fast.
3. **Non-weakening Universal Core:** Never weaken non-waivable security, commit-signing, supply-chain pinning, zero-path-lock `CODEOWNERS`, anti-leak, or non-vacuity constraints, and never add a non-waivable rule ID to `exceptions`.
4. **Workflow supply-chain hygiene:** Every workflow in `.github/workflows/` and `templates/` must declare top-level `permissions: {}`, pin every external `uses:` action to an immutable 40-hex commit SHA, set `persist-credentials: false` on every `actions/checkout`, declare `timeout-minutes` on every non-caller job, omit `pull_request_target`, and omit duplicate `push: branches: [main]` triggers on PR validation workflows.
5. **Accessible-first layered prose & zero broken links:** Open every document with plain English free of upfront jargon, keep internal Markdown links resolving to tracked files, and maintain single-line paragraphs and list items in GitHub drafts and PR templates.
6. **Honest attribution:** Distinguish confirmed owner policy from agent-derived proposals clearly in `INTENT.md` and pull requests; never fabricate owner quotes.
7. **Git & `vandv` hygiene:** Use GPG-signed commits (`commit.gpgsign = true`), Conventional Commit squash PR titles (`type(scope)!: summary`), `vandv run` against `.vandv.yaml`, and the exact four top-level headings from `.github/pull_request_template.md`.

## Local Validation Commands

Run these checks locally before opening a pull request (matching `.vandv.yaml` and `.github/workflows/check.yml`):

```sh
# 1. Run shell syntax, ShellCheck, and the full Tier-2 POSIX/jq repository check
sh -n scripts/check-repo.sh
shellcheck -s sh scripts/check-repo.sh
sh scripts/check-repo.sh

# 2. Run the local vandv validation gate
vandv run --intent "<concise summary of change>"
```

Pull requests automatically run `.github/workflows/check.yml` (`validate`, `lint-workflows` with SHA-256-pinned `actionlint` + `shellcheck` + `zizmor`, and `dependency-review`).

## Documentation SSOT Ownership Map

Each file in `repo-standard` owns one distinct boundary and links rather than duplicating content owned elsewhere:

| File | Authoritative Scope (SSOT) |
| :--- | :--- |
| [`README.md`](README.md) | Plain-English landing overview, Universal Core & Typed Profiles summary, quick adoption, updating, and outbound links |
| [`INTENT.md`](INTENT.md) | Implementation-independent Owner Contract, Radical Simplicity principles, and honest attribution / confirmation status |
| [`schema/repo-standard.schema.json`](schema/repo-standard.schema.json) | Machine-readable Draft 2020-12 JSON Schema encoding Universal Core invariants, 4 orthogonal profiles, operational traits, cross-axis rules, and bounded exceptions |
| [`.repo-standard.json`](.repo-standard.json) | Dogfooded JSON policy manifest for `rbeauchamp/repo-standard` itself |
| [`scripts/check-repo.sh`](scripts/check-repo.sh) | Stage-1 Tier-2 POSIX `/bin/sh` + `jq` + `awk` validator enforcing schema, manifest, workflow, v2 `.vandv.yaml`, link, and zero-leak invariants |
| [`docs/standard/01-universal-core.md`](docs/standard/01-universal-core.md) | Non-negotiable Universal Core governance, Git, ruleset, `vandv`, `CODEOWNERS`, and hygiene rules |
| [`docs/standard/02-profiles-and-exceptions.md`](docs/standard/02-profiles-and-exceptions.md) | Four orthogonal typed applicability profiles, operational traits, exception governance, and Wave-A contradiction resolutions |
| [`docs/standard/03-github-ci-and-releases.md`](docs/standard/03-github-ci-and-releases.md) | GitHub Actions supply-chain rules, CI anti-waste rules (Class A/B/C), release signing, immutable links, and SLSA provenance |
| [`docs/standard/04-lean4-and-verification.md`](docs/standard/04-lean4-and-verification.md) | 3-tier Lean 4 boundary, 5-rung hierarchy, `regula`/`lean-intent`/`lean-no-comments` toolset, proof economy, non-vacuity, and performance discipline |
| [`docs/standard/05-docs-community-and-accessibility.md`](docs/standard/05-docs-community-and-accessibility.md) | Licensing, `THIRD_PARTY_NOTICES.md`, community files, accessible-first writing, dynamic badges, SVGs, and `1280x640` Social Previews |
| [`docs/standard/06-lean4-auditor-architecture.md`](docs/standard/06-lean4-auditor-architecture.md) | Stage-2 pure Lean 4 `RepoStandardCore` + thin CLI drift-auditor architecture and TCB plan |
| [`templates/`](templates/README.md) | Canonical drop-in starter templates and adoption index |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | Contributor invariants, local validation commands, and this documentation ownership map |
| [`AGENTS.md`](AGENTS.md) | Compact machine-agnostic coding-agent operating contract |
| [`SECURITY.md`](SECURITY.md) | Private vulnerability reporting, in-scope bypass classes, and TCB boundaries |
| [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md) | Community conduct standard (Contributor Covenant v2.1) |
| [`CHANGELOG.md`](CHANGELOG.md) | Release and schema history (Keep a Changelog + SemVer) |

## Security & Conduct

- Report security or schema/template bypass vulnerabilities privately per [`SECURITY.md`](SECURITY.md).
- Participate respectfully under [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md).
