# Field-tested Dart & Flutter pitfalls

Distilled from Randal Schwartz's agent "synthetic scars", each one a bug that reached review or
production ([gist](https://gist.github.com/RandalSchwartz/598a1f2b5760a23c1d70b57e9e85393f),
[series](https://dev.to/randalschwartz/series/44156)). Each rule has a matching test: write the
test that would have caught the bug.

## Async gaps and lifecycle

- **One `context.mounted` block for everything after `await`.** Capturing `ScaffoldMessenger.of`
  or `AppLocalizations.of` before the `await` silences `use_build_context_synchronously` but
  still shows snackbars and writes providers after unmount. Put every post-`await` UI call,
  provider write and pop inside `if (context.mounted) { ... }`. Test: unmount while a `Completer`
  holds the future.
- **Modals stay `mounted` while they animate out.** After `await`, pop a sheet or dialog only when
  `context.mounted && (ModalRoute.of(context)?.isCurrent ?? false)`. With `mounted` alone, a sheet
  dismissed mid-request pops the route underneath it.
- **Generation-fence async loads.** Capture `final gen = _generation;` before `await`; after it,
  and in `finally`, touch state only if `!_disposed && gen == _generation`. `reset()` bumps the
  generation and clears the loading flags, so a stale response can't overwrite a newer one.
- **Serialize persist/clear.** A slow `unawaited(storage.write(old))` that finishes after
  `clear()` brings back state after logout. Put writes and clears behind one mutex, or skip a
  write whose generation is stale.
- **Bound remote writes in teardown.** With offline persistence, awaiting a remote write during
  sign-out can hang forever. Add `.timeout(...)`, log the failure, and sign out locally in
  `finally`.
- **No mutation after `close()`.** `undo`/`reset`/`clear` and every code path that resumes after
  an `await` in a Bloc or Cubit check `isClosed` first.

## BLoC / Cubit mechanics

How `flutter_bloc` works underneath
([walkthrough](https://shehanniwanthaka.substack.com/p/how-bloccubit-work-under-the-hood)):
`BlocProvider` is a Provider `InheritedProvider` that closes the bloc on dispose; a bloc is a
broadcast `StreamController`; `BlocBuilder` is a `BlocListener` that calls `setState`.

- **Equal state = no rebuild.** `emit()` drops a state equal to the current one (after the first
  emission). Mutating a list inside the state and re-emitting the same instance updates nothing:
  emit a new immutable state (`copyWith`, value equality).
- **`emit()` after `close()` throws `StateError`.** See the `isClosed` rule above.
- **Listener for effects, builder for UI.** `BlocListener` never rebuilds; navigation and
  snackbars go there, rendering goes in `BlocBuilder`/`BlocSelector`. `listenWhen` and
  `buildWhen` gate each path separately.
- **`context.read` for events, `watch`/builders for render.** `read` in `build` misses updates;
  `watch` outside `build` fails a debug assert.

## Errors

- **Unawaited closures need a `catch`.** `try/finally` in `unawaited(() async {...}())` cleans up
  but lets the exception reach the zone as an uncaught error, which crashes isolates and test runs.
  Use `on Exception catch (e, st)` and route the error to state or `completer.completeError`.
- **Keep the stack trace.** Re-throw an `Error` from a stream `onError` with
  `Error.throwWithStackTrace(error, stackTrace)`, not `throw error`.
- **Audit `on Object`.** Grep `on Object\b` (bare `} on Object {` included). Narrow it to
  `on Exception`, or write the reason next to it. A wide `catch` around platform checks also hides
  `StateError`/`TypeError` bugs, so wrap only the platform call.

## Streams, timers, I/O

- **No `Uri.parse` on interpolated input.** `Uri.parse("https://api/search?q=$query")` reads a
  user's `&` as a separator and `#` as a fragment, so the request is cut or split. Build dynamic URIs
  with `Uri.https(host, path, {"q": query})`, or `base.replace(queryParameters: {...})`, which
  percent-encode each value; keep `Uri.parse` for static or already-encoded strings
  ([tip](https://www.youtube.com/watch?v=-irax5qu6xk)).
- **`Future.timeout()` on `await for` leaks the subscription.** Own the `StreamSubscription`,
  `Timer` and `Completer` yourself and cancel them in `finally`.
- **Cancelling a subscription doesn't finish an awaited `Completer`.** Complete it on cancel, or
  under `restartable()` the earlier handler hangs forever.
- **Subprocesses: drain before cancel.** After `await proc.exitCode`, await the `onDone` of
  stdout and stderr before cancelling, or the last chunks are lost. Decode with
  `const Utf8Decoder(allowMalformed: true)`.
- **`dart:io` JSON needs a charset.** `ContentType.json.mimeType` has no charset, so
  `HttpClientRequest` encodes as latin1 and `write()` throws on `—` or emoji. Use
  `ContentType.json` (it carries `charset=utf-8`) or `req.add(utf8.encode(body))`. Mock
  transports hide this: keep one test against a loopback
  `HttpServer.bind(InternetAddress.loopbackIPv4, 0)` that sends multi-byte text.
- **Upload progress stays below 100% until the server says `200`/`201`.** The local stream
  draining isn't a confirmation. Use `addStream` or forward pause/resume, so backpressure works.

## State management

- **Never make `operator ==` lie** to force a rebuild. Add a `version` int that goes up on every
  emission, so `==` stays reflexive and tests can compare with `equals`.
- **Watch narrow slices.** `ref.watch(p.select((s) => (a: s.value?.a, loading: s.isLoading)))`
  (a record) rather than the whole `AsyncValue<Entity>`, which rebuilds on every keystroke.
- **Use the container's derived values.** If the Cubit exposes a computed value, read that value.
  Don't re-implement the formula in a view selector.
- **Riverpod: no bare `ref.keepAlive()` in `autoDispose.family`.** Close the link from a timer, or
  every parameter ever used stays in memory. In tests, `ref.read(p.future)` on an `autoDispose`
  provider needs a listener (`container.listen`) or it is disposed mid-load.

## Widgets

- **Text field sync compares values, not strings.** In `didUpdateWidget`, overwrite
  `controller.text` only when the parsed value differs from the model by more than display
  rounding. Otherwise typing `68.` turns into `68` under the cursor.
- **Don't mount `child` twice.** A `loadingBuilder`/`errorBuilder` inside a `Stack` that already
  shows `widget.child` returns `const SizedBox.expand()`, not `child`. Test with a `GlobalKey`
  child.
- **Long searchable pickers:** a `DropdownMenu(enableFilter: true)` wired to a free-typed
  controller rewrites its own text. Use a read-only field that opens a searchable sheet or dialog.
- **No `markNeedsBuild` during build.** From a listener or effect, use `addPostFrameCallback`
  with one scheduling flag, and check `mounted` inside the callback.

## Tooling

- In a package whose `pubspec.yaml` declares `environment: flutter:`, `dart run pkg:bin` fails
  version solving: use `flutter pub run pkg:bin`.
- Code shared by a VM CLI and a web app must not import `package:web` / `dart:js_interop`, even
  indirectly: move it to a pure-Dart library.
- A dependency used only by generated code (`intl` for gen-l10n) is not unused, even if `lib/`
  never imports it.
- `git worktree` with FVM: the new worktree has no `.fvm/`, so it uses the global SDK. Link
  `.fvm` from the main checkout, or pin the SDK version again.

## iOS home screen widgets

From a [walkthrough with `home_widget`](https://www.youtube.com/watch?v=c5v0KpgDnZ8):

- Flutter doesn't run inside a WidgetKit extension: draw the widget in SwiftUI and use Flutter
  only to write its data.
- Data goes through an App Group, not a method channel: add the same App Groups capability to
  the Runner and the widget target, with an id that starts with `group.` plus the app's bundle
  id, and pass that id to `HomeWidget.setAppGroupId`. Then `HomeWidget.saveWidgetData` and
  `HomeWidget.updateWidget(iOSName: ...)`.
- The SwiftUI `getTimeline` must read the shared `UserDefaults(suiteName:)` too. Apple's template
  only fills `getSnapshot`, so the widget never shows new data.
- "Cycle inside Runner" build error after adding the extension: in the Runner target's Build
  Phases, move "Thin Binary" to the end.
- iOS limits background refreshes (budget of roughly 15 minutes between timeline reloads):
  push updates when the app runs, don't expect Android-style periodic work.
