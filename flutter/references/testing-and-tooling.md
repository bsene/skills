# Testing & tooling

Sources: [Flutter testing](https://docs.flutter.dev/testing), [Dart tools](https://dart.dev/tools),
[Flutter CLI](https://docs.flutter.dev/reference/flutter-cli), and
[package layout](https://dart.dev/tools/pub/package-layout).

## Test types

| Type        | Scope                          | Tooling                                               |
| ----------- | ------------------------------ | ----------------------------------------------------- |
| Unit        | function, class, view model    | `package:test` / `flutter_test`, fakes over mocks     |
| Widget      | one widget/screen, no device   | `flutter_test`: `testWidgets`, `WidgetTester`         |
| Integration | whole app on a device/emulator | `integration_test` (SDK); `patrol` for native dialogs |

Architecture guidance: unit-test every service, repository and view model (fake the repository);
widget-test views, especially routing and dependency wiring.

## Widget tests

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('increments the counter', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CounterPage()));

    expect(find.text('0'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump(); // tests don't rebuild on their own

    expect(find.text('1'), findsOneWidget);
  });
}
```

- `pump()` renders one frame; `pump(duration)` advances the clock; `pumpAndSettle()` pumps until
  no frames are scheduled (hangs on infinite animations — use `pump(duration)` there).
- Finders: `find.text`, `find.byType`, `find.byKey`, `find.byIcon`. Matchers: `findsOneWidget`,
  `findsNothing`, `findsWidgets`, `findsNWidgets(n)`, `matchesGoldenFile`.
- Give widgets you interact with a `Key` when text or type is ambiguous.
- Integration tests live in `integration_test/`: `flutter test integration_test`.

## Analysis options

```yaml
# analysis_options.yaml (package root, 2-space indent)
include: package:flutter_lints/flutter.yaml # pure Dart: package:lints/recommended.yaml

analyzer:
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true
  exclude:
    - "**/*.g.dart"

linter:
  rules:
    - unawaited_futures
    - discarded_futures
    - cancel_subscriptions
    - prefer_final_locals
    - avoid_catches_without_on_clauses
```

- `package:lints/core.yaml` ⊂ `recommended.yaml` ⊂ `flutter_lints/flutter.yaml`. Add with
  `dart pub add --dev lints` (or `flutter_lints`). New versions can add rules that fail CI: bump
  deliberately.
- `rules:` takes a list (enable) **or** a map (`rule: false`), not both.
- Severity overrides: `analyzer: errors: { unawaited_futures: error }`.
- Suppress narrowly with `// ignore: rule_name` plus a reason; `// ignore_for_file:` only for
  generated files.

## Commands

| Task                  | Flutter project                                            | Pure Dart package           |
| --------------------- | ---------------------------------------------------------- | --------------------------- |
| Format                | `dart format .`                                            | `dart format .`             |
| Analyze               | `flutter analyze`                                          | `dart analyze`              |
| Apply automated fixes | `dart fix --apply`                                         | `dart fix --apply`          |
| Test                  | `flutter test`                                             | `dart test`                 |
| Dependencies          | `flutter pub get/add/outdated`                             | `dart pub get/add/outdated` |
| Run                   | `flutter run -d <device>`                                  | `dart run`                  |
| Profile               | `flutter run --profile`                                    | —                           |
| Build                 | `flutter build <apk/ipa/web/…>`                            | `dart compile exe <file>`   |
| Codegen               | `dart run build_runner build --delete-conflicting-outputs` | same                        |
| Environment check     | `flutter doctor`                                           | `dart info`                 |
| Reset build artifacts | `flutter clean`                                            | delete `.dart_tool/`        |
| Localizations         | `flutter gen-l10n`                                         | —                           |

Preview `dart fix` with `dart fix --dry-run` before applying.

## Package layout

- `pubspec.yaml` (required), `README.md`, `CHANGELOG.md`, `LICENSE` for published packages.
- `lib/` public libraries (`package:<name>/<file>.dart`); `lib/src/` private implementation —
  other packages must not import it.
- `bin/` public executables; `tool/` internal scripts; `test/` with `*_test.dart`;
  `integration_test/`; `example/`; `benchmark/`.
- Commit `pubspec.lock` for apps, not for libraries. Never commit `.dart_tool/`, `build/` or
  `doc/api/`.
