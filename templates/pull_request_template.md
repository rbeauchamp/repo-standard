<!-- Replace this comment with one short paragraph explaining what this change does and why, written for a reader who was not part of the work; this description becomes the squash commit body on main. Keep all four top-level headings below in the exact same text and order, write every paragraph and list item on a single line, and state "None" with a brief reason when a section has nothing to report. For surface: research-mission repos using MISSION.md, rename the first heading to "# Mission accounting", "Intent properties" to "Mission properties", and "Failed intent property" to "Failed mission property". -->

# Intent accounting

- **Intent properties:** <!-- Name ONLY top-level properties stated in INTENT.md that this change depends on or affects; trace any lower-level SPEC.md, SECURITY.md, or CONTRIBUTING.md invariant back to the INTENT.md property it realizes, and update INTENT.md first if the change adds or alters a top-level guarantee. -->
- **Specifications:** <!-- Name every specification, schema, or contract added or altered, stating what it requires, allows, rules out (with examples), and leaves unsaid; write "None" when no specification changes. -->
- **Formal claims:** <!-- Name the theorems, types, or deterministic checks enforcing each property so a reader can locate them directly. -->
- **Trusted base:** <!-- List each unproved assumption this change relies on (such as compiler, OS, or external service behavior) and why it is trusted. -->
- **Shrinking the trusted base:** <!-- Identify which properties still rest on those assumptions and where proving them would remove the need to trust them. -->

# Decisions

- <!-- State each non-obvious decision, the alternatives set aside, and why in one sentence so a later reader can reverse it if needed. Write "None" if no such decision was made. -->

# Accepted risk

- <!-- State each known risk intentionally left open, what could go wrong, why accepting it costs less than guarding against it, and what trigger would make it worth closing. Write "None" if no known risk remains open. -->

# Root cause (defect fixes only)

<!-- For any change that is not a defect fix, replace the bullets below with: Not a defect fix. -->

- **Failed intent property:** <!-- The top-level INTENT.md property that failed. -->
- **Contract:** <!-- The executable contract (proof, type, construction, or check) that prevents this defect class and where this change adds it. -->
- **Assumption:** <!-- Where earlier reasoning relied on an informal assumption instead of that contract. -->
- **Class:** <!-- The defect class, the search command or inventory used to find every member, and how each member was resolved (fixed here, filed as an issue, or recorded under Accepted risk). -->
- **Chain:** <!-- Link-by-link trace from original intent through specification, design, code, checks, and instructions to the root link changed in this PR. -->
