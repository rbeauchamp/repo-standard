# `<research-project-name>` — Scientific Mission

## Plain-English Overview

Describe in plain, accessible language the scientific question or grand challenge this repository investigates, why it matters, and what counts as genuine progress. Use `MISSION.md` strictly for `surface: research-mission` repositories (never alongside `INTENT.md`, and never `VISION.md`).

## Mission Properties (Implementation-Independent)

State the non-negotiable scientific, methodological, and verification invariants that every experiment, proof, and code change must uphold:

1. **Scientific claim honesty:** Separate proved theorems, conditional results, empirical observations, and open targets unambiguously.
2. **Evaluation boundary integrity:** Preserve strict separation between development work and held-out or sealed evaluation benchmarks.
3. **Formal core verification:** Keep the core algorithmic definitions and safety invariants formally proved under strict kernel checking with an explicitly itemized Trusted Computing Base.

## Radical Simplicity

A scientific architecture, formal model, proof, or experiment is complete only when nothing left can be removed without losing required explanatory power, experimental rigor, or verified guarantees.

- **Single authoritative mechanism:** Maintain one clean formulation per scientific concept and one authoritative verification pipeline—never accumulate overlapping parallel prototypes or dead proof cones.
- **Subtraction over layering:** When a hypothesis is falsified or a mechanism is superseded, delete or archive its obsolete proof and code cone in the same change (or open a tracked retirement issue immediately).
- **Non-weakening boundaries:** Simplicity never weakens evaluation air-gaps, theorem hypotheses, kernel replay, or clean-room review protocols.

## Honest Attribution & Authority Boundaries

Distinguish confirmed human owner mission commitments from delegated autonomous research proposals explicitly. Never synthesize owner quotes or conflate autonomous proposals with human-owner confirmation.
