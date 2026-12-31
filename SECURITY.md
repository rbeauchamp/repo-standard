# Security Policy

## Plain-English Overview

`repo-standard` defines the repository governance, CI supply-chain, verification, and documentation standard along with its machine-readable JSON Schema (`schema/repo-standard.schema.json`) and canonical starter templates (`templates/`). A security or soundness vulnerability in this repository is anything that allows an insecure workflow, supply-chain loophole, unpinned action, waiver of a non-waivable security rule, or unsafe template pattern to pass validation or be recommended to adopting repositories.

## Reporting a Vulnerability

Please report security and policy-soundness vulnerabilities **privately** using [GitHub's private vulnerability reporting for rbeauchamp/repo-standard](https://github.com/rbeauchamp/repo-standard/security/advisories/new).

- **Do not** open public issues, pull requests, or comments describing unpatched security flaws, schema bypasses, or exploitable workflow templates.
- Include the affected commit or release tag, the affected file or schema rule, minimal reproduction steps, and observed versus expected behavior.
- Maintainers respond on a best-effort basis with no contractual SLA.

## In-Scope Vulnerability Classes

- **Schema enforcement bypasses:** Any crafted `.repo-standard.json` manifest that disables a non-waivable Universal Core security rule, enables contradictory visibility/security combinations, or smuggles disallowed `allowed_actions` settings past `schema/repo-standard.schema.json` or `scripts/check-repo.sh`.
- **Template supply-chain flaws:** Any template under `templates/` or `.github/workflows/` containing shell injection, unpinned actions, excessive `permissions:`, credential persistence, unverified remote script execution, or unsafe `pull_request_target` patterns.
- **Validation workflow flaws:** Any defect in `scripts/check-repo.sh` or `.github/workflows/check.yml` that silently skips schema validation, workflow hygiene enforcement, or public-leak scanning.

## Out-of-Scope / Trusted Computing Base Assumptions

- GitHub's own Actions runner isolation, ruleset enforcement, CodeQL engine, and OpenSSF Scorecard infrastructure.
- Local repository operators bypassing branch protection or modifying files outside reviewed pull requests.
- Downstream repositories that copy templates without configuring the documented GitHub branch and tag rulesets.

## Verification & Release Integrity

All workflows in this repository declare top-level `permissions: {}`, pin every external action to an immutable 40-hex commit SHA, disable credential persistence on checkout (`persist-credentials: false`), and run strictly on GitHub-hosted `ubuntu-24.04` runners. Once SemVer releases (`v*`) are enabled, tags will be GPG-signed and protected by an active GitHub `release-tags` ruleset with immutable releases enabled.
