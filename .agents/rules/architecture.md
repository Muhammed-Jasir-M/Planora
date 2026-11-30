# Architecture Rules — Planora

Layer flow, import boundaries, and how to handle the places where the code already breaks them. Facts about folders live in `.agents/references/project-structure.md`; tracked violations live in `.agents/references/known-issues.md`.

## 1. Layer flow

```
UI (screen/widget) -> BLoC -> Repository -> DBHelper -> SQLite
```

- UI dispatches events and reads state. It never queries `DBHelper` or SQL.
- BLoCs call repositories. They never import `BuildContext`, widgets, or `DBHelper`.
- Repositories are the only classes that call `DBHelper` (plus the composition root, §3).
- `data/` never imports `features/` or `shared/`.
- Do not skip layers, even for "just one read".

## 2. Import boundaries for new and changed code

| From | May import | Must not import |
|---|---|---|
| `features/<a>/` | `core/`, `data/models`, `shared/`, its own folder | `features/<b>/` widgets or BLoCs |
| `shared/widgets/` | `core/`, `data/models` (read-only types) | any `features/` file |
| `data/` | `core/` constants only where unavoidable | `features/`, `shared/`, widgets |
| `core/` | `data/`, its own folders | `features/` |

- A widget needed by two or more features must live in `shared/widgets/` and must not import any feature. **Promoting an existing widget is a refactor: ask first.**
- If your task seems to require a forbidden import, stop and report it instead of adding the import.

## 3. Composition root

`lib/main.dart` constructs `DBHelper`, repositories, services, and BLoCs and injects them through constructors. This is intentional and is the only place besides repositories where `DBHelper` may be instantiated. Do not introduce a service locator, DI package, or abstract repository interfaces without an approved architecture change.

## 4. Existing violations (do not copy, do not silently fix)

These are tracked, not precedent. Fixing one requires explicit scope approval.

| Pattern | Tracked as |
|---|---|
| `shared/` importing features (`floating_button.dart`, `task_tile.dart`) | KI-09 |
| Cross-feature widget imports (insights → profile, task → category) | KI-10 |
| `BackupService` using `DBHelper` directly; `profile.dart` using `bloc.taskRepo` / `bloc.categoryRepo` | KI-11 |
| Inconsistent service construction | KI-12 |
| Bootstrap duplicating `UserService`; `ThemeBloc` using `GetStorage` | KI-13 |

When you must edit one of these files, keep your change behavior-neutral with respect to the violation: do not add a second violation next to it.

## 5. Features and BLoCs

- Not every feature has a BLoC. Only `task` and `category` own `bloc/` folders; others use the global BLoCs through `context.read` / `BlocProvider`. Do not create a new BLoC unless the feature needs state that no existing BLoC owns, and say so in the plan.
- Feature-specific widgets stay in `features/<feature>/widgets/`.
- Analytics and KPI calculations currently live partly in widgets (KI-48). New aggregations belong in a repository or BLoC, not in a widget's `build`.

## 6. Services

- `core/services/` holds cross-cutting services. A service must not import feature widgets.
- Services that touch storage go through repositories unless the service is the persistence boundary itself (`LockService` with secure storage). Anything else needs approval.

## 7. Unapproved architecture changes

The following are never part of an ordinary task: new state-management packages, repository interfaces, moving folders, renaming layers, changing the layer flow, enabling new platforms, or adding dependencies. Propose them in the plan and wait for approval.
