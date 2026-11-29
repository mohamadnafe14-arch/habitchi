# Habitchi

Offline-first habit tracker with gamification (Android + iOS).
Tagline: **Build habits. Evolve yourself.**

## Current status

M0 foundation: DI, GoRouter, provisional theme, Hive CE settings, native +
animated splash, minimal onboarding and a placeholder home screen. Habit
management, tracking, analytics, notifications, gamification and home widgets
are intentionally deferred to later milestones.

## Setup

```sh
flutter pub get
dart run build_runner build
dart run flutter_native_splash:create --path=flutter_native_splash.yaml
flutter run
```

## Verification

```sh
dart format --set-exit-if-changed lib test
flutter analyze --fatal-infos
dart run tool/check_file_lines.dart
flutter test
```

The 100-code-line checker covers Dart, Kotlin and Swift and ignores generated
files and configuration. See `AGENTS.md` for architecture and Git rules.

## Platform notes

- Application/bundle id: `com.mohamadnafe14.habitchi`.
- Android release signing is still the template debug key; replace before release.
- iOS builds are not validated on Linux; validate with macOS/Xcode when available.
