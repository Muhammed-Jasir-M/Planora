# Flutter and Dart Rules — Planora

General coding conventions. Token values are in `.agents/references/design-tokens.md`; UI-specific rules are in `.agents/rules/ui-and-design-system.md`; tracked deviations are in `.agents/references/known-issues.md`.

## 1. Language and style

- Dart `^3.14.0` (`pubspec.yaml`), sound null safety by default. The analyzer uses plain `flutter_lints` with no strict flags, so do not claim "strict mode".
- Naming: `UpperCamelCase` types, `lowerCamelCase` members, `snake_case.dart` files, `_` prefix for private members. Design-system classes use the `D` prefix (`DColors`, `DSizes`, `DButton`).
- Specify generic types explicitly. Avoid `dynamic` except at JSON boundaries and convert there.
- Avoid `!`. Use `?.`, `??`, or an explicit guard unless an immediately preceding check makes it safe.
- No unused or redundant imports. Do not import `dart:ui` when `material.dart` already provides the symbol.

## 2. Modern API usage

Use `CardThemeData` (not the `CardTheme` widget) in `ThemeData`, `WidgetStateProperty` (not `MaterialStateProperty`), and `Color.withValues(...)`. Follow the deprecations of the Flutter version that CI uses (3.50.1). Since Flutter 3.47, `package:flutter/material.dart` and `package:flutter/cupertino.dart` are deprecated in favor of `package:material_ui/material_ui.dart` and `package:cupertino_ui/cupertino_ui.dart`; import the new packages in app code. Check the installed SDK before assuming SDK behavior from memory.

## 3. Widgets

- Use `const` constructors and instances wherever possible.
- `build()` is pure: no `Future`/`Stream` work, no repository or database calls, no controller creation, no `setState`, and no dispatching events.
- Prefer private `StatelessWidget` classes over helper methods that return `Widget`.
- Size guideline: keep widgets under about 150 lines. Three files already exceed it (KI-42); do not grow them, and extract a section if your task touches that area and extraction is in scope.
- Lists use `ListView.builder` or slivers. Wrap heavy chart painting (`fl_chart`) in `RepaintBoundary`.
- Avoid unbounded `IntrinsicHeight`/`IntrinsicWidth` (KI-37).
- Design values (colors, spacing, radii, font sizes) come from tokens. See `.agents/rules/ui-and-design-system.md` §1 for the exact rule and its one-off exception.

## 4. Lifecycle

Any `StatefulWidget` that creates a `TextEditingController`, `FocusNode`, `AnimationController`, `ScrollController`, `PageController`, or `StreamSubscription` disposes it in `dispose()`. Check `context.mounted` after every `await` before using `context`.

## 5. Errors and logging

- Wrap database, file I/O, notification, and biometric calls in `try/catch`. Catch specific exceptions first.
- No new silent catches (KI-43). Never swallow an error without at least reporting it through state or `debugPrint`.
- Show users readable messages, not `e.toString()` (KI-22).
- `debugPrint` is the only logging mechanism. Do not log PINs, backup contents, or task text that could be personal, and do not introduce a logging package.
- Do not add artificial `Future.delayed` waits (KI-44).

## 6. Async

- No unchecked casts on `Future.wait` results; keep types (KI-20).
- Do not start overlapping loads. Check whether the BLoC already loads on construction (KI-19) before adding another dispatch in `initState`.

## 7. Dependencies and tooling

- Do not add, remove, or upgrade a dependency without approval, including the unused ones (KI-47).
- No new font families and no new `GoogleFonts.*` calls (KI-34).
- Formatting: format the Dart files **you changed**; do not reformat unrelated files, which hides the real diff.
- Verification commands and honesty rules are in `.agents/rules/testing-and-quality.md`.
