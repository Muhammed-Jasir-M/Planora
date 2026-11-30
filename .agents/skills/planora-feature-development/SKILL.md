---
name: planora-feature-development
description: >-
  Use when adding or extending a Planora feature: new screens, task or category capabilities,
  insights, settings, notifications, backup behavior, or persistence changes. Drives a plan-first,
  layer-ordered workflow with scope approval, schema and reference updates, and honest verification.
---

# Planora Feature Development

Read first: `AGENTS.md`, `.agents/references/project-structure.md`, `.agents/references/known-issues.md`, and the rule files for each layer you will touch. UI work also follows `.agents/skills/planora-ui-development/SKILL.md`.

## Workflow

1. **Clarify the goal** and the user-visible behavior. State assumptions. Ask only what blocks the design.
2. **Plan before editing.** Write a short plan listing: files to create or change per layer, new events/states, schema or format impact, notification impact, backup/restore impact, shared widgets reused or added, and tests. Name any registered known issues the feature touches by ID.
3. **Get scope approval** when the plan includes any of: a schema change, a new dependency, a new BLoC, a new shared widget, promoting a widget to `shared/`, a platform/permission change, or touching a known issue. Do not proceed on those items without approval.
4. **Build in layer order**, bottom up:
   1. Data: model (`toMap`/`fromMap`/`copyWith`) and repository, then migration if approved (`.agents/rules/data-and-sqlite.md` §5).
   2. State: BLoC events and states, immutable updates, readable errors (`.agents/rules/state-management.md`).
   3. UI: reuse `component-catalog.md` widgets, tokens only, loading/empty/error states (`.agents/rules/ui-and-design-system.md`).
   4. Cross-cutting: notifications (cancel on delete, KI-04), refresh of derived data (KI-03), backup/restore compatibility (`db-schema.md` §9).
5. **Respect boundaries.** No new `shared/` → `features/` imports, no cross-feature widget imports, no direct `DBHelper` access outside repositories, no new date parser, no new raw colors/sizes.
6. **Do not grow big files** (`tasks_screen.dart`, `task_form.dart`, `profile.dart`; KI-42). Put new UI in new focused widgets.
7. **Verify** per `.agents/rules/testing-and-quality.md` and say what was not verified.
8. **Update references** in the same change: `db-schema.md` for data changes, `component-catalog.md` for shared widgets, `design-tokens.md` for tokens, `project-structure.md` for folders/services/dependencies, and `known-issues.md` for issues you resolved or newly found (with approval).

## Feature checklist

- [ ] Scope and plan agreed; approvals recorded.
- [ ] Layers respected; dependencies unchanged unless approved.
- [ ] Tokens and shared widgets used; light and dark considered.
- [ ] Error, empty, and loading states handled.
- [ ] Data formats unchanged or documented (`dd/MM/yyyy`, `hh:mm a`).
- [ ] Notifications and backup/restore impact assessed.
- [ ] Controllers and subscriptions disposed; no work in `build()`.
- [ ] References updated; known issues untouched or explicitly approved.

## Report format

```
Feature: <one line>
Files changed by layer: data / state / UI / other
Approvals used: <list or "none needed">
Known issues touched or noticed: <IDs>
Verified: <how> | Not verified: <what>
References updated: <files>
Follow-ups proposed (not done): <list>
```
