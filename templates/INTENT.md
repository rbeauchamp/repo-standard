# `<project-name>` — Project Intent

## Plain-English Overview

Describe in two or three warm, jargon-free sentences what problem this repository solves for its users and why it exists. Keep internal module names, proof terms, and file paths out of this opening paragraph.

## Owner Contract (Implementation-Independent Properties)

List the top-level properties that any acceptable implementation must uphold, stated so a reader can tell when a property fails:

1. **Core correctness property:** Describe the primary guarantee this software makes over its inputs and outputs.
2. **Fail-closed safety boundary:** Describe what the software must refuse rather than silently guessing or succeeding with exit `0`.
3. **Trusted Computing Base honesty:** State clearly what stays verified versus what rests on external tools, compilers, or operating system behavior.

## Radical Simplicity

An API, specification, proof, or implementation is not complete merely because it works; it is complete only when nothing left can be removed without losing required capability, clarity, or guarantees.

- **Single authoritative mechanism:** Every behavioral decision, policy boundary, contract, and persistence record has one authoritative owner and code path—no parallel control planes, overlapping mode flags, duplicate concepts, or redundant extension layers.
- **Deterministic boundaries over prose guesswork:** Whenever the system already observes the state needed to pause, refuse, or advance, enforce that boundary in types, proofs, or code rather than shipping ambiguous knobs backed by written warnings.
- **Subtraction over layering:** When a simpler mechanism replaces an older one, delete the superseded code, flag, workaround, or fallback path in the same change. Any unavoidable external compatibility bridge must state an explicit retirement date and measurable exit trigger.
- **Minimal justified surface area:** Every public interface, command, flag, configuration key, abstraction, and document must earn its ongoing cognitive, verification, and failure-mode cost against the simplest sound alternative.
- **Non-weakening boundaries:** Radical simplicity is never literal code-golfing and never removes trust boundaries, security guards, formal proofs, or operational constraints.

## Honest Attribution

Distinguish confirmed human owner requirements from agent-proposed refinements transparently. Record verified owner confirmations in your confirmation log (`specification/confirmation.md`), tracking issues, or Git history—never fabricate or paraphrase owner quotes.
