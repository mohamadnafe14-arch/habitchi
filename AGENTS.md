# Habitchi — Agent & Contributor Guidelines

Habitchi is an offline-first, cross-platform habit tracker with gamification, built for
Android and iOS. This file is the authoritative working agreement for every milestone.

## 1. Technology stack

- Flutter 3.50.0 / Dart 3.14.0 (keep `pubspec.yaml` SDK constraint in sync).
- MVVM: Cubit is the ViewModel. No Domain layer. Repository pattern for data access.
- GetIt + Injectable for dependency injection; GoRouter for navigation.
- Hive CE (`hive_ce` / `hive_ce_flutter`) for local persistence. Never use legacy `hive`.
- Material widgets come from `package:material_ui/material_ui.dart` on Flutter 3.50.
  `package:flutter/material.dart` is a deprecated shim — do not use it in new code.
- Flutter Test + Mocktail (+ bloc_test) for tests; GitHub Actions for CI.
- `fpdart` for expected application failures. Cloud sync is out of scope.

## 2. Architecture

- **Feature-first.** Each feature owns its presentation and data layers:
  `lib/features/<feature>/presentation/` and `lib/features/<feature>/data/`.
- Repositories, data sources, feature-specific models, Cubits, states and UI live with
  their feature. Do **not** create a global `lib/data/` directory for all repositories.
- `lib/core/` holds only genuinely cross-cutting, shared code (e.g. Hive bootstrap,
  shared constants, pure utilities, shared models used by several features).
- `lib/app/` is the composition root: application widget, DI, router, theme.
- `lib/shared/` holds reusable UI components used by more than one feature.
- Keep it simple: no unnecessary abstractions, no extra architectural layers, no
  overengineering. Prefer one small class per file.
- Cubits emit immutable states; repository interfaces exist only where they enable
  meaningful test doubles.
- Repositories return `Result<T>` (`Either<Failure, T>`) for operations that can fail
  with expected application errors. Keep the shared typedef and broadly reusable
  `Failure` types in `core/`; keep feature-specific failures next to their feature.
- Cubits handle `Left` and `Right` explicitly and expose loading/success/failure states.
  UI shows meaningful failures and offers retry where recovery is possible. Unexpected
  exceptions are caught at application or Cubit boundaries, never swallowed.

## 3. Strict 100-line file limit

- Maximum **100 actual code lines per source file**, enforced for `.dart`, `.kt`, `.swift`.
- "Actual code lines" means every line that is not blank and not comment-only.
  Declarations, executable statements, braces and imports all count.
- Exempt: generated files (`*.g.dart`, `*.freezed.dart`, `*.config.dart`, generated mocks),
  configuration files, lockfiles, and build/tool output directories.
- Do not artificially split code into meaningless files to satisfy the limit. Extract
  only along real responsibility boundaries (page / cubit / state / widget / helper).
- CI runs `dart run tool/check_file_lines.dart` and fails on any violation. Every
  milestone and feature branch must pass it.

## 4. Git branching and milestone execution

- The original commit `a29d981` is immutable. `main` is never reset, rewritten or deleted.
- Every milestone has an integration branch named `milestone/<id>-<name>`, created from
  the current approved baseline (normally `main`).
- Implementation happens on focused child branches named `feature/<id>-<focus>`, each
  created from the milestone integration branch. Never work directly on `main` or the
  milestone branch, and never start a dependent branch before its prerequisites land.
- One focused responsibility per child branch. Do not multiply branches for trivial
  work, and do not split tightly coupled work artificially.
- Commit with meaningful Conventional Commit messages (`feat:`, `fix:`, `docs:`,
  `build:`, `ci:`, `test:`, `refactor:`, `chore:`).
- Merge each completed child branch into the milestone branch with `--no-ff` to preserve
  the merge commit, then delete the child branch locally once it is safe.
- Keep the milestone integration branch until the whole milestone is complete and audited.
- Never push any branch, never force-push, and never merge a milestone into `main`
  without explicit user approval.
- If an unexpected Git state or conflict appears, stop and report it. Do not use
  destructive recovery commands (`reset --hard`, `clean -fd`, forced checkout, etc.).
- At milestone completion: run the full verification suite, review the complete diff,
  deliver a report (branches, commits, tests, limitations), then wait for approval.

## 5. Verification gate (every branch)

```sh
dart format --set-exit-if-changed lib test
flutter analyze --fatal-infos
dart run tool/check_file_lines.dart
flutter test
```

Generated code is committed. Rebuild and verify it is current before merging:

```sh
dart run build_runner build
git diff --exit-code -- lib
```

Only add dependencies actually required by the current milestone. Defer charts,
notifications and home-widget packages to their own milestones. Verify new dependency
and generated-code compatibility before integrating it.

## 6. Approved product/technical decisions

- Application/bundle id: `com.mohamadnafe14.habitchi`.
- Provisional design tokens: purple + neon green; subject to later design approval.
- Fixed predefined habit categories initially; no user-defined categories yet.
- UUID string identifiers are planned for offline records; add `uuid` only when records
  exist. No cloud sync or Hive encryption in M0.
- Notifications: inexact scheduling by default in a later milestone, with optional
  exact scheduling only where permitted.
- Home widgets (later milestones): Android `RemoteViews` (Kotlin), iOS WidgetKit +
  SwiftUI, platform-independent snapshot contract, deep link into the app with
  confirmation and undo.
- iOS builds cannot be validated on Linux. Prepare iOS code and state that limitation;
  validate with macOS/Xcode when available.
