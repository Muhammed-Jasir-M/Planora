# Testing and Quality Rules — Planora

What "done" means, what can and cannot be verified, and how to report it honestly. Current state is tracked in `.agents/references/known-issues.md` (KI-45, KI-46) and `.agents/references/project-structure.md`.

## 1. Current state (VERIFIED)

- `test/widget_test.dart` is the untouched counter template. It pumps `MyApp` without BLoC providers and expects a counter UI that does not exist, so it would likely fail if run (KI-45).
- CI (`.github/workflows/android-build.yaml`) only builds Android. It runs no analyzer, formatter check, or tests (KI-46).
- The "zero problems" policy is therefore a convention, not an enforced gate. The local Flutter version and the analyzer's current output are UNKNOWN.

## 2. Definition of done

A change is done when all of these hold:

1. It does what the approved scope says and nothing more (`AGENTS.md` §6).
2. It follows the relevant rule files and adds no new instances of tracked patterns.
3. Every file you changed is formatted and, if you were allowed to run it, the analyzer reports no new problems in those files.
4. Behavior that your change affects was verified in a way you can name (test, command output, or reading the code path), or you say it was not verified.
5. Any reference that your change made inaccurate is updated in the same change (`AGENTS.md` §5).
6. Known issues you fixed are marked `Resolved`; known issues you noticed but did not fix are listed in your report.

## 3. Commands

Run only when your environment permits executing commands and the user has not forbidden it. Never run them on your own initiative in an audit-only or read-only task.

- `dart format <changed files>`: format only the files you changed.
- `flutter analyze`: compare against what existed before; do not "fix" unrelated warnings.
- `flutter test`: run the tests that exist and any you added. Report that the template test fails if it does (KI-45); do not rewrite it unless the task says so.
- Do not run dependency commands (`flutter pub add/upgrade/get`), builds, or code generation unless the task requires it and the user allows it.

## 4. Honest reporting

- Never claim "0 errors, 0 warnings, 0 infos" unless you ran the analyzer and saw that output. If you did not run it, write "not run".
- Do not claim a bug is fixed from code reading alone when runtime behavior is the question (state suppression, notifications, biometrics, overflow). Say "fixed in code, not run".
- Do not weaken or delete a test to make it pass.

## 5. Writing tests (when the task includes them)

- Wrap widgets under test with the providers they need (`ThemeBloc`, `TaskBloc`, `CategoryBloc`). A bare `MyApp()` will not work.
- Highest-value targets from the audit: `TaskModel`/`CategoryModel` equality and `copyWith`, `TaskBloc` toggle emission (KI-15), date parsing (KI-41), backup export/restore round trip (KI-01), and repository queries.
- Do not add a test dependency (mocking, FFI SQLite, etc.) without approval; check `pubspec.yaml` for what already exists first.
- Tests must not depend on the real database file, device time zone, or notification plugin; isolate or fake those boundaries.
- Name the test file after the unit under test (`task_bloc_test.dart`) and mirror the `lib/` path under `test/`.

## 6. Manual verification checklist for UI changes

Because rendered behavior is UNKNOWN for most screens (KI-40), state which of these you checked and which you did not: light theme, dark theme, small phone width, large system font scale, empty/loading/error states, keyboard open, and the lock screen path if lock was touched.

## 7. Pull-request or change summary

Every change report lists: files changed, what was verified and how, what was not verified, known issues touched or noticed (by ID), and any reference or rule updated.
