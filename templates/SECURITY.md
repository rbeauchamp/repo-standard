# Security Policy

## Plain-English Overview

Replace this paragraph with two plain-English sentences describing what `<owner>/<repo>` does and what constitutes a security or soundness vulnerability in this project (for example, any input that bypasses validation, weakens a formal proof boundary, breaks checksum verification, or compromises a user's machine).

## Reporting a Vulnerability

Please report security and soundness vulnerabilities **privately** using GitHub Private Vulnerability Reporting:

- `https://github.com/<owner>/<repo>/security/advisories/new`

Guidelines for reporters:

- **Do not** open public issues, pull requests, or comments describing unpatched vulnerabilities, soundness bypasses, or exploit inputs.
- Include the affected commit or release tag, minimal reproduction steps, observed versus expected behavior, and the affected security or soundness boundary.
- Maintainers respond on a best-effort basis with no contractual SLA.

## In-Scope Vulnerability Classes

- **Core soundness or validation bypasses:** Any crafted input or configuration accepted contrary to `INTENT.md` and `SPEC.md`.
- **Proof-boundary or gate bypasses:** Any `sorry`, unauthorized axiom, hidden panic, or disconnect between verified specifications and executing binaries.
- **Supply-chain or installer flaws:** Checksum verification bypasses, symlink or path-traversal writes, or shell injection in launchers or `.github/workflows/`.

## Out-of-Scope / Trusted Computing Base Assumptions

List the explicit Trusted Computing Base boundaries outside this repository's proved guarantees:

- The Lean 4 kernel, standard logical axioms (`propext`, `Quot.sound`, `Classical.choice`), and host C compiler/linker (where applicable).
- GitHub's runner isolation, branch/tag ruleset infrastructure, and host operating system security boundaries.

## Release Verification

Official releases are built by `.github/workflows/release.yml` from GPG-signed SemVer tags (`v*`) protected by active GitHub `release-tags` rulesets with immutable releases enabled. Verify downloaded release archives against `SHA256SUMS.txt` and—on SLSA-enabled public repositories—`gh attestation verify` before execution.
