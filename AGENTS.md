# Agent Instructions — `rbeauchamp/repo-standard`

Read [`INTENT.md`](INTENT.md) and [`CONTRIBUTING.md`](CONTRIBUTING.md) before changing rules, schemas, workflows, or templates in this repository.

## Mandatory Invariants

1. **Public-only, zero-leak repository:** Never mention private repositories, private collaborator handles, machine-local filesystem paths, ULIDs, internal runtime tokens, secrets, or sealed evaluation data anywhere in tracked files, commits, issues, or pull requests.
2. **Dogfood every rule locally:** Every change must keep `.repo-standard.json` and `templates/repo-standard.json` valid against `schema/repo-standard.schema.json` via `sh scripts/check-repo.sh`, keep zero Python or Tier-3 languages anywhere in the repository, keep `.vandv.yaml` v2-clean with `verify.tests_as_evidence.policy: forbid` and an authentic non-vacuous `list_command`, keep all workflows on top-level `permissions: {}` with 40-hex SHA-pinned actions and `persist-credentials: false`, and keep every internal Markdown link resolving cleanly.
3. **One owner per rule (Radical Simplicity):** Never duplicate normative tables across multiple Markdown files. Keep machine-checked constraints in `schema/repo-standard.schema.json`, normative prose in one chapter under `docs/standard/`, and drop-in starter files under `templates/`.
4. **Honest attribution:** Distinguish confirmed owner requirements from agent-proposed standardizations in `INTENT.md` and pull requests. Never fabricate or rewrite human owner quotes.
5. **Accessible-first writing:** Open every document with a warm, jargon-free plain-English overview before layering into schemas, rule IDs, or formal architectures.
6. **Git & GitHub hygiene:** Use GPG-signed commits, Conventional Commit squash PR titles (`type(scope)!: summary`), zero AI co-author commit trailers, single-line GitHub paragraphs and list items, and the exact four top-level headings in `.github/pull_request_template.md`.
7. **Lean 4 boundary for future tooling:** Stage 1 stays strictly free of Tier-3 general-purpose code (Markdown, Draft 2020-12 JSON Schema, JSON manifests, and the Tier-2 POSIX/jq validator `scripts/check-repo.sh`). Any compiled drift auditor introduced in Stage 2 must follow the Tier-1 Lean 4 architecture in [`docs/standard/06-lean4-auditor-architecture.md`](docs/standard/06-lean4-auditor-architecture.md) (`Regula`, `lean-intent`, `lean-no-comments`, zero `import Lean` in runtime binaries).
