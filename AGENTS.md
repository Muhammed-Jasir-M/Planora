# Planora — Agent Instructions

Planora (repository `Dedo-Todo-App`, formerly `dedo`) is an offline-first Flutter app for tasks, schedules, and productivity analytics with local SQLite storage, reminders, app lock, and backup/export. This file is the **entry point and index** for every AI agent and engineer. It is deliberately short: detailed rules live in `.agents/rules/`, verified facts live in `.agents/references/`, and task workflows live in `.agents/skills/`.

## 1. Loading these instructions

**Do not assume your tool discovers `.agents/` automatically.** Most tools do not. Read the files explicitly.

1. Read this file completely.
2. Read `.agents/references/known-issues.md` (short scan; it lists what is already broken or inconsistent).
3. Use the change-type router in §7 to open the matching rule files, references, and skill. Open them with your file-reading tool before editing code.
4. If you cannot read a file the router names, say so and stop instead of guessing its contents.

| Agent / tool | How it reaches these instructions |
|---|---|
| Claude Code | Reads `CLAUDE.md` at the repo root, which delegates here. It does not auto-load `.agents/**`; follow step 3 above |
| Gemini (CLI, Antigravity, others) | Reads `GEMINI.md` at the repo root, which delegates here. Follow step 3 above |
| Codex, Cursor, and other tools that read `AGENTS.md` | Read this file; follow steps 2 and 3. Confirm your tool version actually loads it |
| Any other agent, or when unsure | Ask the user to start the session with: "Read AGENTS.md in the repo root and follow its loading steps before doing anything else." |

Pointer files (`CLAUDE.md`, `GEMINI.md`) contain no rules of their own. Never duplicate rules into them.

## 2. Authority precedence

When sources disagree, the higher one wins:

1. **Actual source code and configuration**: `lib/**`, `pubspec.yaml`, `analysis_options.yaml`, platform manifests, `splash.yaml`, CI workflow.
2. **Verified references**: `.agents/references/*.md`.
3. **Rules and skills**: `.agents/rules/*.md`, `.agents/skills/*/SKILL.md`, and this file.
4. **Human-facing documentation**: `README.md` and similar. These are known to be out of date (KI-49).
5. **Pointer files**: `CLAUDE.md`, `GEMINI.md` (they carry no authority).

Within a tier, a more specific file overrides a more general one. Rules that quote a fact must point to the reference, not repeat it.

## 3. Project snapshot (pointers, not copies)

| Need | Read |
|---|---|
| Folder map, entry point, services, dependencies, platforms | `.agents/references/project-structure.md` |
| Colors, typography, sizes, contrast, PROPOSED tokens | `.agents/references/design-tokens.md` |
| Reusable widgets, duplicates, loading/empty/error patterns | `.agents/references/component-catalog.md` |
| Schema, migrations, stored formats, backup shape | `.agents/references/db-schema.md` |
| Known defects and technical debt (stable IDs `KI-nn`) | `.agents/references/known-issues.md` |

Quick orientation: Flutter, Dart `^3.7.0`, Material 3, `flutter_bloc` with `ThemeBloc`/`TaskBloc`/`CategoryBloc`, `sqflite`, primary color `#00B2E7`. Layering is `UI → BLoC → Repository → DBHelper → SQLite`. Anything more specific must come from the references.

## 4. Non-negotiable rules

1. **Respect layers.** UI never touches `DBHelper` or SQL; BLoCs never touch SQL; `data/` never imports `features/` or `shared/`; `shared/` never imports `features/`; features do not import each other's widgets. Details: `.agents/rules/architecture.md`.
2. **Tokens, not literals.** No new raw colors, spacing, radii, or font sizes in widgets; reuse shared widgets. Details: `.agents/rules/ui-and-design-system.md`.
3. **Never mutate state.** No in-place changes to lists or models held in BLoC state. Details: `.agents/rules/state-management.md`.
4. **Do not compare `dd/MM/yyyy` or `hh:mm a` strings as text**, and do not add another date parser. Details: `.agents/rules/data-and-sqlite.md`.
5. **Schema, dependency, permission, signing, CI, and platform changes need explicit approval** (§6).
6. **Be honest about verification.** Never claim analyzer, test, or runtime results you did not obtain. Details: `.agents/rules/testing-and-quality.md`.
7. **Protect user data and secrets.** Never describe backups or the PIN as encrypted; never log secrets or personal task content. Details: `.agents/rules/security-and-privacy.md`.
8. **Do not copy known-issue patterns** and do not cite them as precedent.

## 5. Truth maintenance

- **Implementation wins over documentation.** If a rule, reference, README, or skill disagrees with the code, trust the code, tell the user, and do not "fix" the code to match the document.
- **Update references in the same approved change** whenever your change alters what a reference describes: schema or formats → `db-schema.md`; tokens → `design-tokens.md`; shared widgets → `component-catalog.md`; folders, services, dependencies, startup flow → `project-structure.md`; issue status → `known-issues.md`.
- If you discover that a reference is already wrong, report it and propose the correction. Apply it only as part of an approved change.
- Rules must point to references for volatile values (hex codes, sizes, schema, versions) instead of restating them.

## 6. Scope control and known issues

- **Do the task asked, no more.** Do not refactor, reformat unrelated files, migrate raw values, delete dead code, or upgrade dependencies as a side effect.
- **Do not fix unrelated known issues automatically.** If a registered issue touches your files or behavior, name it by ID in your plan or report, and ask before including it in scope.
- **Ask for scope approval before:** schema changes; new or changed dependencies; new BLoCs, services, or architecture patterns; promoting a widget to `shared/`; touching more than one registered issue; changing backup/restore, lock, or notification behavior; editing platform files, CI, signing, or branding.
- New problems you find: report them. Register them in `known-issues.md` only with the user's approval (next free ID; IDs are never reused).
- Fixing a registered issue with approval means marking it `Resolved` in the same change.
- If a request conflicts with these instructions, say so and ask, rather than silently choosing one.

## 7. Change-type router

| Change type | Read first | Skill |
|---|---|---|
| UI / widget / theme / screen | `.agents/rules/ui-and-design-system.md`, `design-tokens.md`, `component-catalog.md`, `.agents/rules/flutter-and-dart.md` | `.agents/skills/planora-ui-development/SKILL.md` |
| BLoC / state / events | `.agents/rules/state-management.md`, `.agents/rules/architecture.md` | `.agents/skills/planora-feature-development/SKILL.md` (or bug-fixing for defects) |
| Database / model / repository / backup / dates | `.agents/rules/data-and-sqlite.md`, `.agents/references/db-schema.md`, `.agents/rules/architecture.md` | `.agents/skills/planora-feature-development/SKILL.md` |
| Lock, PIN, permissions, notifications, exports | `.agents/rules/security-and-privacy.md`, `.agents/rules/data-and-sqlite.md` | feature-development or bug-fixing |
| Bug fix | `.agents/references/known-issues.md`, rules for the touched layer | `.agents/skills/planora-bug-fixing/SKILL.md` |
| New feature | `.agents/references/project-structure.md`, all rules for touched layers | `.agents/skills/planora-feature-development/SKILL.md` |
| Tests / quality | `.agents/rules/testing-and-quality.md` | feature-development or bug-fixing |
| Dependencies / platform / CI / signing | `.agents/rules/flutter-and-dart.md` §7, `.agents/rules/security-and-privacy.md` §4, `.agents/references/project-structure.md` | none: requires explicit approval |
| Documentation or instruction-file edits | this file §2 and §5, `.agents/references/known-issues.md` | none: keep references, rules, and skills consistent |

## 8. Definition of done and reporting

Before reporting a task complete, confirm: scope matched what was approved; layers and tokens respected; references updated; touched files formatted and the analyzer/tests run **if your environment allows**, or explicitly marked "not run"; known issues touched or noticed listed by ID. The full checklist and report format are in `.agents/rules/testing-and-quality.md` §2 and §7.

CI does not currently run the analyzer, formatter check, or tests (KI-46), so these checks are only as strong as the agent's own honesty.

## 9. Maintenance of this system

- `AGENTS.md` stays an index. Add detail to a rule, reference, or skill, not here.
- Every file path mentioned in any instruction file must exist. When you rename or remove an instruction file, fix every pointer in the same change.
- Allowed instruction files: `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.agents/references/{known-issues,design-tokens,component-catalog,db-schema,project-structure}.md`, `.agents/rules/{architecture,data-and-sqlite,flutter-and-dart,security-and-privacy,state-management,testing-and-quality,ui-and-design-system}.md`, `.agents/skills/{planora-bug-fixing,planora-feature-development,planora-ui-development}/SKILL.md`.
