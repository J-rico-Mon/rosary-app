This is a Flutter app for iOS and Android. Prioritize mobile-first patterns, accessibility and offline use.

## Commands

```bash
flutter pub get        # install dependencies
flutter analyze        # lint and type-check
flutter test           # engine and content tests
dart format .          # format
flutter run            # run on a device
```

Run `flutter analyze` and `flutter test` before declaring any task done.

## Structure

- `lib/engine/` is pure Dart with no Flutter imports. Keep it that way so it stays easy to test.
- Screens live in `lib/screens/`, shared widgets in `lib/widgets/`.
- All user-facing text comes from `assets/content/<language>/ui.json` through `Ui.s()`. Never hard-code copy in widgets. When a screen needs a new string, add it to `ui.json` and to `Ui.requiredKeys`.
- Colors and type come from `lib/theme/app_theme.dart`. Don't use raw hex values in screens.

## Rules

- `android/` and `ios/` are generated once with `flutter create .` and then committed. Change native settings there (app name, icons, permissions), not by hand-editing generated build files.
- Add packages with `flutter pub add <package>`. Prefer packages from flutter.dev or dart.dev publishers.
- Keep every tappable control at least 44×44 and give icon-only buttons a tooltip or semantics label.
