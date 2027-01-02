---
name: flutter
description: >
  Idiomatic Dart and Flutter — Effective Dart, null safety, patterns/records/sealed classes,
  async and isolates, analysis options, app architecture (MVVM, repositories), state,
  performance, layout constraints, testing, and the dart/flutter CLIs.

  TRIGGER when: Dart or Flutter code (.dart files, pubspec.yaml, analysis_options.yaml);
  widgets, StatelessWidget/StatefulWidget, setState, BuildContext, ChangeNotifier, provider,
  go_router; null safety, late, `!`, records, patterns, switch expressions, sealed/final/base
  classes, extension types; Future/Stream/async*/Isolate.run/compute; flutter_test,
  testWidgets, pumpWidget; dart format/analyze/fix, flutter run/test/build; json_serializable;
  jank, rebuilds, "BoxConstraints forces an infinite width"; or "is this idiomatic Dart/Flutter";
  Dart and Flutter MCP server, `dart mcp-server`, agent skills or rules for Flutter; Firebase AI Logic,
  Genkit Dart, GenUI, Flutter AI Toolkit, MediaPipe in a Flutter app.

  DO NOT USE for language-agnostic architecture choices (`the-architect`) or generic test
  strategy (`testing`).
metadata:
  user-invocable: "false"
---

# Dart & Flutter

Primary references: [dart.dev](https://dart.dev/) (docs reflect Dart 3.14) and
[docs.flutter.dev](https://docs.flutter.dev/) (docs reflect Flutter 3.50). When a rule here and
the official docs disagree, the docs win and the rule should be updated.

## Follow the project

Use the repository's Flutter/Dart SDK constraint (`environment:` in `pubspec.yaml`), its
`analysis_options.yaml`, state-management package and test layout. Don't add a state-management
or codegen package the project doesn't already use without asking.

## Route to references

→ **Dart language & Effective Dart** (naming, null safety, patterns, records, class modifiers,
extension types, async/streams/isolates, error handling) → [references/dart.md](references/dart.md)
→ **App architecture & state** (views, view models, repositories, services, unidirectional data
flow, ephemeral vs app state, navigation, JSON) → [references/architecture.md](references/architecture.md)
→ **Performance, layout & adaptive UI** (rebuild cost, saveLayer, lazy lists, constraints,
MediaQuery, accessibility) → [references/performance-and-layout.md](references/performance-and-layout.md)
→ **Testing & tooling** (unit/widget/integration tests, analysis options, lints, CLI commands,
package layout) → [references/testing-and-tooling.md](references/testing-and-tooling.md)
→ **AI** (Dart and Flutter MCP server, agent plugin, skills and rules; Firebase AI Logic, Genkit,
GenUI, AI Toolkit, MediaPipe) → [references/ai.md](references/ai.md)
→ **Field-tested pitfalls** (async gaps, modal dismissal, generation fencing, stream/subprocess
leaks, `dart:io` JSON charset, Riverpod keepAlive, text-field sync) → [references/pitfalls.md](references/pitfalls.md)
→ **Boundaries beyond Flutter's guide** (hexagonal, functional core) → `the-architect` skill
→ **ClojureDart** (`.cljd`, `cljd.flutter`) → `lisper` skill

## Non-negotiables

1. **Run the tools.** `dart format .`, then `flutter analyze` (or `dart analyze` for pure Dart),
   then `flutter test` (or `dart test`). Fix analyzer findings; don't silence them with
   `// ignore:` unless the reason is written next to it.
2. **Lints on.** `package:flutter_lints/flutter.yaml` for Flutter, `package:lints/recommended.yaml`
   for Dart. Turn on `strict-casts`, `strict-inference`, `strict-raw-types` for new code.
3. **No dropped futures.** Await them, or wrap in `unawaited(...)` when fire-and-forget is
   intended. After an `await` in a widget, check `context.mounted` before using `BuildContext`
   (`use_build_context_synchronously`).
4. **Null safety is a type, not a hint.** Prefer flow promotion and null-check patterns over `!`.
   `late` only when initialisation is guaranteed and you never need to ask "is it set?".
5. **Closed sets are `sealed`.** Model states/results as a `sealed` class + exhaustive `switch`
   expression, not booleans or `default` branches.
6. **Logic out of widgets.** Views render state and forward events; view models hold UI logic;
   repositories own data. Widgets stay small and `const` where possible.
7. **Lazy lists.** `ListView.builder` / `GridView.builder` for anything long or unbounded.
8. **Catch with `on`.** Catch `Exception` types for expected failures, never `Error`; use
   `rethrow` to keep the stack trace.

9. **Design libraries are packages.** `package:flutter/material.dart` and `package:flutter/cupertino.dart` are
   deprecated from Flutter 3.50 (opt-in since 3.47). Depend on the flutter.dev-published
   [`material_ui`](https://pub.dev/packages/material_ui) /
   [`cupertino_ui`](https://pub.dev/packages/cupertino_ui) and import `package:material_ui/material_ui.dart` / `package:cupertino_ui/cupertino_ui.dart`.
   `dart fix --apply` migrates the imports. On an older SDK, keep the old imports. Source:
   [official migration guide](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui).

## Quick idioms

```dart
sealed class LoadState {}
final class Loading extends LoadState {}
final class Loaded extends LoadState { Loaded(this.items); final List<Item> items; }
final class Failed extends LoadState { Failed(this.error); final Exception error; }

Widget build(BuildContext context) => switch (state) {
      Loading() => const CircularProgressIndicator(),
      Loaded(:final items) => ItemList(items: items),
      Failed(:final error) => ErrorView(message: '$error'),
    }; // exhaustive: adding a subtype is a compile error here

Future<void> save() async {
  await repository.save(draft);
  if (!context.mounted) return; // async gap guard
  Navigator.of(context).pop();
}
```
