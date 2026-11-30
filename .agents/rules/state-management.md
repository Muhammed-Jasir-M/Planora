# State Management Rules — Planora

Rules for `flutter_bloc` usage. Folder facts: `.agents/references/project-structure.md`. Tracked defects: `.agents/references/known-issues.md` §C.

## 1. Inventory (VERIFIED at audit)

| BLoC | Location | State type |
|---|---|---|
| `ThemeBloc` | `lib/core/theme/bloc/` | raw `ThemeMode` (events are `@immutable`, not `Equatable`; KI-21) |
| `TaskBloc` | `lib/features/task/bloc/` | `TaskState` (real data state is `TaskDataLoaded`; dead states `TaskLoaded`, `WeeklyStatsLoaded`, `StreakLoaded`; KI-17) |
| `CategoryBloc` | `lib/features/category/bloc/` | `CategoryState` (`CategoryLoading`, `CategoryLoaded`, `CategorySuccess`, `CategoryError`) |

All three are provided at the app root in `main.dart`. `TaskBloc` and `CategoryBloc` take their repositories (and `TaskNotificationHelper`) through the constructor.

## 2. Events

- Events are named imperatively (`LoadTasks`, `ToggleTaskStatus`) and carry immutable payloads.
- New events in task/category BLoCs extend the existing `Equatable` base and implement `props` correctly.
- Register handlers with `on<Event>(...)` in the constructor.
- Do not dispatch events from `build()`.

## 3. States

- New states extend the feature's `Equatable` state base with a correct `props` list.
- Before adding a state, check what already exists. Do not emit or build on the dead states in KI-17. Do not create parallel lifecycle states (`Initial`/`Loaded`) just to match a template; match the BLoC you are editing.
- A state's collections must not be mutated after emission.

## 4. Immutability (high-risk area)

- Never mutate `_currentTasks` (or any list or model held in BLoC state) in place and re-emit the same instance. This is the defect in KI-15: Equatable plus an identical list instance can suppress the emission.
- Build a new list (`List.of(...)`, `map`) and use `copyWith` for models. `TaskModel` has no value equality and `CategoryModel` compares only `id` (KI-16), so list equality is unreliable; do not depend on it to detect change.
- A fix for KI-15 or KI-16 is a model-plus-BLoC change and needs scope approval.

## 5. Handlers and errors

- Wrap every async handler body in `try/catch` and emit the feature error state on failure.
- Error messages shown to users must be readable, not raw `e.toString()` (KI-22). Do not add more raw exception strings.
- Preserve types when combining futures (`Future.wait`; KI-20).
- Cancelling or replacing in-flight work: no transformers exist today. Do not add `bloc_concurrency` or a debounce package without approval; if you need sequencing, say so in the plan.

## 6. UI integration

- **No reaching into BLoC internals.** UI must not read `bloc.taskRepo` or `bloc.categoryRepo` (KI-11). Add or reuse an event.
- `BlocBuilder`: provide `buildWhen` in code you add or touch whenever only part of the state matters. No `buildWhen` exists anywhere today (KI-18); do not sweep the codebase.
- `BlocListener`: side effects only (SnackBars, navigation, dialogs). Add `listenWhen` when it would otherwise fire on unrelated states.
- `BlocConsumer`: only when both are needed.
- Do not add another load dispatch in `initState` without checking the constructor-time `RefreshAllData()` (KI-19).
- After any bulk data change (restore, reset, seed), dispatch the event that refreshes all derived data, not just task and category lists (KI-03).

## 7. Theme state

`ThemeBloc` persists `light`/`dark`/`system` in `GetStorage`. Leave this path alone unless the task is about theming. Changing the state type from `ThemeMode` is an approved-change item.
