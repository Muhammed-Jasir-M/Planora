---
name: planora-bug-fixing
description: >-
  Use when fixing a defect, crash, wrong behavior, or regression in Planora (Flutter task app).
  Enforces minimal, scoped fixes: check the known-issues register, locate the root cause across
  UI, BLoC, repository, and SQLite layers, fix only what was approved, and report related issues
  without fixing them.
---

# Planora Bug Fixing

Read first: `AGENTS.md`, `.agents/references/known-issues.md`, and the rule files that match the layer you will touch (`.agents/rules/architecture.md`, `.agents/rules/state-management.md`, `.agents/rules/data-and-sqlite.md`, `.agents/rules/flutter-and-dart.md`).

## Workflow

1. **Restate the bug** in one or two sentences: expected vs actual behavior, where it appears, how it was observed. If you cannot tell what is broken, ask one focused question.
2. **Check the register.** Search `.agents/references/known-issues.md` for the files and behavior involved. If the bug *is* a registered issue (for example KI-01, KI-15, KI-23), say so and use its ID. If related issues exist, note them but do not widen scope.
3. **Locate the root cause by reading the real code path**, following UI → BLoC → repository → `DBHelper`. Open the files; do not rely on memory or documentation. If code and docs conflict, code wins.
4. **Classify confidence** of your diagnosis as VERIFIED (seen in code), INFERRED (implied, not run), or UNKNOWN. Many runtime effects here are INFERRED (state suppression, notifications, FK behavior), so say so.
5. **Propose the smallest fix** in the plan: files, the change, and what you will not touch. If the fix needs a model, schema, or architecture change, or touches a second registered issue, stop and ask for scope approval.
6. **Apply the fix** following the rules. Typical traps:
   - Mutating state-held lists or models in place (KI-15).
   - Comparing `dd/MM/yyyy` strings as text (KI-06, KI-41).
   - Reaching around a repository or through `bloc.taskRepo` (KI-11).
   - Swallowing the error you were supposed to surface (KI-43).
   - Forgetting derived data or notifications after bulk changes (KI-03, KI-04).
7. **Verify** per `.agents/rules/testing-and-quality.md`. Prefer a test that fails before and passes after when tests are in scope. State what you could not run.
8. **Update references** in the same change: mark a fixed register item `Resolved` with a one-line note; update `db-schema.md`, `design-tokens.md`, `component-catalog.md`, or `project-structure.md` if the fix changed what they describe.

## Do not

- Fix unrelated known issues, refactor, reformat unrelated files, or upgrade dependencies "while you are here".
- Edit CI workflows, signing, `applicationId`, or platform manifests unless the task is explicitly about them.
- Claim a runtime bug is fixed if you only read the code.

## Report format

```
Bug: <one line>
Root cause: <file:area> (VERIFIED/INFERRED/UNKNOWN)
Fix: <what changed, files>
Known issues: fixed <IDs> | related, not fixed <IDs>
Verified: <how> | Not verified: <what>
References updated: <files or "none needed">
Questions / scope approval needed: <or "none">
```
