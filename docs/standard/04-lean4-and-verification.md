# 04 — Lean 4, Deductive Engineering & Verification Standard

## Plain-English Overview

In Lean 4, proofs are checked once before the software ships and then erased at compile time—so verified programs run at native compiled speed with zero runtime proof overhead. To get that benefit reliably, repositories must keep their language boundaries clean, prevent hidden loopholes that sneak past a green build, prove specifications independently of implementations, and write code that stays fast and simple to maintain.

This chapter defines the **3-Tier Lean 4 Language Boundary**, the **5-Rung Invariant Hierarchy**, the required Lean verification toolset (`rbeauchamp/regula`, `rbeauchamp/lean-no-comments`, `rbeauchamp/lean-intent`), and core Lean 4 deductive engineering principles (linking to [`rbeauchamp/regula`'s `STANDARD.md`](https://github.com/rbeauchamp/regula/blob/main/STANDARD.md) for rule-level enforcement details rather than duplicating them).

## 1. Three-Tier Lean 4 Language Boundary

All code-bearing repositories follow a strict three-tier language boundary:

- **Tier 1 — Authored & shipped software (Lean 4 only):** Lean 4 is the sole approved general-purpose programming language for all new repositories, new general-purpose tools, plugins, shared infrastructure, and empirical NFR harnesses. Follow functional-verification best practices: pure functional core / dumb imperative shell, immutable data, explicit intent properties, preconditions, postconditions, and invariants, semantics captured by pairing inductive syntax (ADTs) with a mathematical interpretation function or relation, and Curry-Howard proofs establishing that implementations satisfy their specifications.
- **Tier 2 — Non-logic glue, declarative DSLs, external verifiers & thin C FFI (standing-permitted):**
  1. Non-logic configuration, CI, build, and plugin manifests (YAML, JSON, TOML, `Makefile`, `plugin.json`/`hooks.json`) and minimal fail-closed POSIX `/bin/sh` binary-bootstrap, checksum-verification, or `exec` launchers containing zero domain logic.
  2. Domain-inherent declarative DSLs and schemas required by a substrate or external dev/CI verifier (such as SQL/DDL for SQLite with all business logic in Lean, or small `.tla`/`.cfg`/`.smt2` models checked by SHA-256-pinned external verifiers—zero authored Python/Java/C++, never shipped in runtime, never replacing Lean core proofs).
  3. Thin `0%`-domain-logic C FFI OS/library bindings inside Lean's dumb shell (`fsync`/`F_FULLFSYNC`, `flock`, `O_NOFOLLOW`, `setpgid`, `sqlite3`, etc.), compiled with `-std=c11 -O2 -fPIC -Wall -Wextra -Werror`, kept outside Regula's claimed targets, and explicitly itemized in the repository's Trusted Computing Base (TCB).
- **Tier 3 — Other general-purpose languages (explicit per-repository owner approval required):** Never introduce Python, Go, Rust, JS/TS, Java, or substantive C/C++ without explicit owner approval. Legacy non-Lean repositories remain under `verification: non-lean-grandfathered` with a mandatory `traits.sunset_plan` until retired or migrated.

## 2. Five-Rung Invariant Enforcement Hierarchy

When choosing how to enforce any invariant, climb as high as possible and record why no higher rung applies:

1. **Unrepresentable illegal states:** Encode the invariant directly in types (`Subtype`, `Fin`, closed `inductive` sum types) so bad states cannot be constructed.
2. **True-by-construction relations:** Construct outputs through inductive relations or proof-bearing builders that maintain the invariant automatically.
3. **Exhaustive compiler checks over closed finite domains:** Replace open strings, flags, or parallel optional fields with finite `inductive` domains checked exhaustively by `match`.
4. **Machine-checked universal proofs:** Prove behavioral properties (`∀ x`) directly over the executing Lean definition.
5. **Invariant-derived runtime guards at admission boundaries:** Validate untrusted external bytes/files/OS responses once at the boundary (reading via the owning system, treating empty-without-proof as failure) into proof-bearing types.

Spend code enforcement only where violation causes serious or hard-to-undo harm. Before removing or narrowing any existing guard, derive every reaching caller, configuration, and command route through the owning system and state in the pull request what happens on each (a silent wrong result under exit `0` is never cheap or exempt).

## 3. Mandatory Verification Toolset (`lean-core-proved` & `lean-core-tested-shell`)

Every Lean 4 repository pins one uniform Lean toolchain (currently `leanprover/lean4:v4.37.1` across public exemplars) and integrates three complementary tools:

1. **Strict `rbeauchamp/regula` linting (`traits.regula_mode: in-tree | out-of-tree`):**
   - Run `lake build --wfail` plus Regula (`standard-logical`, or stricter `choice-free`/`kernel-only` where desired) over claimed verification and decision targets, rejecting `sorry`, project/unknown axioms, native-proof axioms, disallowed axioms, `partial`/`unsafe`/loops/`partial_fixpoint`, unproved `@[implemented_by]`/`@[extern]`/`@[init]`/foreign `@[csimp]`, hidden runtime panics, non-`module` files, and unused direct imports (`RG1001–RG1006`, `RG1010–RG1013`, `RG2001`, `RG3010`).
   - Hand-rolled `grep` or ad-hoc `#print axioms` scripts never substitute for Regula.
   - Pure `*Core` modules stay claimed in `defaultTargets`; thin `*CLI` shells and `0%`-logic C FFI stay unclaimed and itemized in the TCB.
   - Zero-dependency foundational libraries (such as `rbeauchamp/lean-intent`) preserve zero `[[require]]` dependencies and run Regula via `regula_mode: out-of-tree` (`REGULA_PROOF`).
2. **Ratcheted Lean comment ban (`rbeauchamp/lean-no-comments`, `traits.lean_no_comments: true`):**
   - Enforce `no-comments check` in local gates and CI across all four Lean comment forms (`--`, `/- ... -/`, `/-- ... -/`, `/-! ... -/`) against `.no-comments.json` and `comment-ratchet.json` (`0` comments from commit 1 on all new Lean repositories; strictly downward-only ratchet on legacy drains).
   - Limit `.no-comments.json` `exclude` patterns to narrow, explicitly justified exceptions (such as literate documentation).
3. **Intent-first formal specifications (`rbeauchamp/lean-intent`, `traits.lean_intent_mode: isolated-spec | in-tree`):**
   - Adopt `lean-intent` (`O2–O5`, `Degenerate`, `Cone`, refinement proofs, and grounded plain-English restatements with zero synthetic owner attribution) for non-trivial decision-bearing contracts.
   - Tool, CLI, and plugin repositories (`arda`, `regula`, `lean-no-comments`, `hard-to-vary`, `vandv`) isolate `lean-intent` inside an independent `specification/` Lake sub-package (`isolated-spec`) so shipped runtime binaries carry zero specification weight.
4. **Tests vs. proofs boundary:**
   - Under `lean-core-proved` (`verify.tests_as_evidence.policy: forbid`), never add unit, property, or scenario tests as correctness evidence; turn test gaps into types, invariants, or kernel proofs, and reserve empirical runs strictly for irreducibly empirical questions.
   - Under `lean-core-tested-shell` (`verify.tests_as_evidence.policy: allow`, e.g., `rbeauchamp/vandv`), keep pure `*Core` 100% proof-verified with zero unit tests inside `*Core`, confining tests strictly to real OS, FFI, SQLite, Git, and black-box CLI integration harnesses outside the pure core.

## 4. Deductive Engineering, Proof Economy & Lean 4 Performance Discipline

The following engineering principles complement Regula's automated checks (see [`rbeauchamp/regula/STANDARD.md`](https://github.com/rbeauchamp/regula/blob/main/STANDARD.md) for deep technical details):

- **Non-vacuity dual:** Never stop at a soundness proof alone. Always pair every specification with non-vacuity witnesses—an admitted valid input and a refused violating input—plus proofs that trivial/degenerate implementations (always accepting or always rejecting) fail the specification.
- **Specification / model firewall & honest claim boundaries:** Write specifications independently of implementation code so specs do not merely transcribe implementation bugs. Explicitly separate independent-model theorems from executable-definition proofs, distinguish effect trees from wrapper execution, and state exact semantic domains, hypotheses, and TCB assumptions.
- **Proof economy (four cost domains):** Minimize total verification cost across (1) definition structure (preferring clean algebraic representations over index arithmetic), (2) tactic/automation clarity (kernel-checked `simp`, `omega`, `decide +kernel`, induction—never `native_decide`), (3) elaboration and kernel replay time (keeping per-module elaboration bounded), and (4) maintenance churn. Treat a proof far harder than the code it covers as a design warning to simplify the code first; falsify mechanisms cheaply before investing heavy proof effort.
- **Honest research statements:** For open or conditional scientific theorems, clearly distinguish adequacy, conditional completeness, and unproved open targets—never overstating partial results.
- **Faithful explanation fidelity (strictly in external Markdown):** Because Lean source files obey `lean-no-comments` (zero inline docstrings), all human-readable explanations live in external Markdown (`README.md`, `SPEC.md`, `specification/README.md`). Every prose summary of a proved theorem must faithfully match its exact quantifiers, domains, hypotheses, execution boundary, and linked Lean declaration name.
- **Mutation qualification for checkers:** Qualify deterministic checkers and validation gates via deliberate-break (red mutation) and restored-green sensitivity checks so silent no-op passes cannot hide regressions.
- **Lean 4 runtime performance & binary-size hygiene:**
  - **Zero `import Lean` in shipped runtime CLIs:** Linking the Lean metaprogramming/compiler library bloats binaries from ~`1.5–5 MiB` to ~`180+ MiB`. Runtime CLI executables link only `Init`/`Std` plus minimal C FFI, achieving ~`3–4 ms` cold startup.
  - **Measure the actual compiled execution mode:** Benchmark native compiled binaries, not interpreter evaluation.
  - **Preserve exclusive RC ownership:** Structure updates on `Array`, `ByteArray`, and `HashMap` linearly (single live reference) so Lean mutates buffers in place without copying; pre-size collections (`Array.mkEmpty`), prefer concrete numeric representations (`UInt64`, `UInt32`, `USize` where bounded), eliminate intermediate list/string passes, and build large outputs incrementally rather than via quadratic concatenation.
