# Flutter & Dart Coding Standards — Planora (Dedo)

These standards govern all Dart and Flutter code written in this project. Every engineer and AI agent must adhere to them.

---

## 1. Official Dart & Flutter Conventions

- **Language Level**: Dart 3.7+ with strict sound null safety.
- **Naming Conventions**:
  - `UpperCamelCase` (PascalCase) for classes, enums, typedefs, and extension names (`TaskBloc`, `CategoryModel`, `TaskFilter`).
  - `lowerCamelCase` for variables, parameters, getters, setters, and methods (`taskRepository`, `insertTask()`, `getAllCategories()`).
  - `lowercase_with_underscores` (snake_case) for file and folder names (`task_tile.dart`, `db_helper.dart`, `task_repository.dart`).
  - Prefix private members with `_` (`_repository`, `_db`, `_onLoadTasks()`).

---

## 2. Null Safety & Type Safety

- **Avoid Force Unwraps (`!`)**:
  - Never use `!` on nullable variables unless guarded by an immediate prior assertion or null check.
  - Prefer null-aware operators (`?.`, `??`, `??=`) or explicit condition guards (`if (item != null)`).
- **Strong Typing**:
  - Specify generic types explicitly: `List<TaskModel>`, `Map<String, dynamic>`, `Future<int>`.
  - Avoid raw `dynamic` unless interacting with untyped JSON or external dynamic maps. If `dynamic` is unavoidable, validate and convert at the boundary.

---

## 3. Widget Architecture & Performance Optimization

- **Const Constructors**:
  - Add `const` to constructors and widget instantiations wherever properties are compile-time constants.
  - This informs Flutter's framework to skip subtree rebuilds during change notifications.
- **Centralized Constants Enforcement**:
  - **NEVER** declare raw color hex codes (`Color(0xFF...)`), ad-hoc color variables, or magic spacing numbers in single widget/screen files.
  - **ALWAYS** import and consume constants from `DColors` (`lib/core/constants/colors.dart`) and `DSizes` (`lib/core/constants/sizes.dart`).
  - If a new semantic token, border color, or size is required, add it to `DColors` or `DSizes` first.
- **Pure `build()` Methods**:
  - Keep the `build()` method strictly declarative.
  - **Forbidden inside `build()`**:
    - Asynchronous calls (`Future`, `Stream`).
    - Repository or database invocations.
    - Creating controllers (`TextEditingController`, `AnimationController`, `ScrollController`).
    - Modifying state (`setState`, adding BLoC events).
- **Widget Decomposition**:
  - Keep widgets focused and small (< 150 lines per widget).
  - Extract complex subtrees into dedicated private `StatelessWidget` classes rather than helper methods returning `Widget` (classes provide proper `const` caching and element lifecycle).
- **Repaint Boundaries**:
  - Wrap high-frequency or complex graphics (e.g. `fl_chart` in `profile/widgets/todo_trend_chart.dart`, `insights/`, animations) with `RepaintBoundary` to isolate repaint operations.

---

## 4. Lifecycle & Resource Management

- **Controller & Subscription Disposal**:
  - Any `StatefulWidget` allocating a `TextEditingController`, `FocusNode`, `AnimationController`, `ScrollController`, or `StreamSubscription` **MUST** release it in `dispose()`:
    ```dart
    @override
    void dispose() {
      _controller.dispose();
      _focusNode.dispose();
      _subscription?.cancel();
      super.dispose();
    }
    ```

---

## 5. Error & Exception Handling

- **Granular Try-Catch**:
  - Wrap database, file I/O, notification, and biometric operations in dedicated `try-catch` blocks.
  - Catch specific exceptions before fallback `catch (e)`.
- **User-Facing Feedback**:
  - Do not silently swallow exceptions or print to console in production.
  - Pass user-friendly error messages through BLoC error states to display in `SnackBar` or alert dialogs.

---

## 6. Zero Problems Policy & Linter Compliance

- **Zero Problems in IDE Policy**:
  - Code must produce **0 errors**, **0 warnings**, and **0 informational lints** in the editor.
  - **No Unused Imports**: Never leave unused imports.
  - **No Redundant Imports**: Never import `dart:ui` when importing `package:flutter/material.dart` (which already exports `FontFeature`, `Color`, etc.).
  - **Flutter 3.29+ / Dart 3.7+ Compatibility**: Always use modern Flutter SDK types:
    - Use `CardThemeData` in `ThemeData.cardTheme`, NOT `CardTheme` (which is a widget).
    - Use `WidgetStateProperty` instead of deprecated `MaterialStateProperty`.
- The codebase adheres to `package:flutter_lints/flutter.yaml`.
- Run before finalizing any changes:
  ```bash
  flutter analyze
  dart format lib/
  ```
- **Zero tolerance**: All changes must leave the IDE with 0 problems.
