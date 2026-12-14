# App architecture & state

Source: [Flutter app architecture guide](https://docs.flutter.dev/app-architecture). For
language-agnostic boundary styles (hexagonal, clean, functional core) see `the-architect`.

## Layers

| Layer               | Component      | Responsibility                                                                                                                                 |
| ------------------- | -------------- | ---------------------------------------------------------------------------------------------------------------------------------------------- |
| UI                  | **View**       | Renders VM state, forwards events. Only simple `if`s on VM flags, animation, layout from screen size, simple routing. Usually a screen.        |
| UI                  | **View model** | Pulls from repositories, transforms data (filter, sort, combine), holds UI state, exposes commands. One view ↔ one view model.                 |
| Domain _(optional)_ | **Use case**   | Only when logic merges several repositories, is complex, or is reused by several view models. Not one per data access.                         |
| Data                | **Repository** | Single source of truth for one data type: maps service data to domain models, caching, errors, retry. Repositories don't depend on each other. |
| Data                | **Service**    | Stateless wrapper over one data source (REST, platform API, files). Returns `Future`/`Stream`.                                                 |

Each layer talks only to its neighbours; the UI doesn't know the data layer exists.

## Principles

- **Unidirectional data flow:** state flows down (repository → view model → view); events flow
  up (view → view model method → repository). The repository returns the new value; the view
  model stores it and notifies the view.
- **UI is a function of state.** Models are immutable; derive values with getters rather than
  storing duplicates.
- **Single source of truth:** only the owning repository mutates a data type.
- **Depend on abstractions:** declare repositories as `abstract interface class` so dev, staging
  and test implementations swap in via dependency injection.

## Recommendation strength (from the guide)

- **Strongly recommended:** separate UI and data layers; repositories + services; MVVM;
  no logic in widgets; unidirectional data flow; immutable models; dependency injection;
  abstract repositories; test services, repositories and view models with unit tests, views with
  widget tests; prefer fakes over mocks.
- **Recommended:** commands for UI events; `freezed` or `built_value` for immutable models;
  `go_router` for navigation; conventional names (shared widgets under `ui/core/`).
- **Conditional:** `ChangeNotifier`/`Listenable` for view updates (personal preference); a
  domain layer only when view models get crowded or logic repeats; separate API and domain models
  only in large apps.

## Errors across layers

The guide's case study returns `Future<Result<T>>` from services and repositories, with `Ok` and
`Error` subtypes. Model it as a `sealed` class so the view model has to handle both:

```dart
sealed class Result<T> {
  const Result();
}
final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}
final class Error<T> extends Result<T> { // guide naming; shadows dart:core Error
  const Error(this.error);
  final Exception error;
}

Future<Result<Booking>> fetch(String id) async {
  try {
    return Ok(await _api.getBooking(id)); // await inside try, or the catch is skipped
  } on Exception catch (e) {
    return Error(e);
  }
}
```

## Feature sketch

```dart
abstract interface class TodoRepository {
  Future<Result<List<Todo>>> fetchAll();
}

class TodoListViewModel extends ChangeNotifier {
  TodoListViewModel(this._repository);
  final TodoRepository _repository;

  List<Todo> _todos = const [];
  List<Todo> get todos => _todos;
  bool _loading = false;
  bool get loading => _loading;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    switch (await _repository.fetchAll()) {
      case Ok(:final value):
        _todos = value;
      case Error(:final error):
        _todos = const [];
        debugPrint('$error');
    }
    _loading = false;
    notifyListeners();
  }
}

class TodoListScreen extends StatelessWidget {
  const TodoListScreen({super.key, required this.viewModel});
  final TodoListViewModel viewModel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) => viewModel.loading
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                itemCount: viewModel.todos.length,
                itemBuilder: (context, i) => TodoTile(todo: viewModel.todos[i]),
              ),
      );
}
```

## State management

- **Ephemeral state** (current tab, animation progress, a text field) lives in one widget:
  `StatefulWidget` + `setState`, scoped to the smallest subtree that changes.
- **App state** (session, preferences, cart) is shared and often persisted: put it in a view
  model or repository and expose it via `ChangeNotifier`/`ValueNotifier`, `InheritedWidget`, or
  a package the project already uses (`provider`, Riverpod, BLoC…).
- No hard rule: ask "who needs it?" — one widget means ephemeral. Promote it when that changes.

## Navigation

- Small apps without deep links: `Navigator.of(context).push(MaterialPageRoute(...))`.
- Deep links, web URLs, nested navigators: a `Router`-based package — `go_router` is the
  recommended default (`context.go('/details/42')`).
- Avoid named routes (`pushNamed` + `MaterialApp.routes`) for new apps: fixed deep-link
  behaviour and no browser forward.
- Only page-backed routes are deep-linkable; routes pushed imperatively or with `showDialog`
  aren't.

## JSON

- Small models: `jsonDecode`/`jsonEncode` from `dart:convert` with `fromJson`/`toJson`,
  validated with patterns (see [dart.md](dart.md#records-patterns-switch)) and unit-tested.
- Medium and large projects: `json_serializable` with `build_runner`.

  ```sh
  flutter pub add json_annotation dev:build_runner dev:json_serializable
  dart run build_runner build --delete-conflicting-outputs
  ```

  `@JsonSerializable(explicitToJson: true)` for nested objects, `fieldRename: FieldRename.snake`
  for snake_case APIs, `@JsonKey(name: ...)` per field. Flutter has no runtime reflection, so
  serialization is manual or generated.
