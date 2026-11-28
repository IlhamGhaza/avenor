# AVENOR Mobile — State Management with GetX

GetX is fast to write and easy to misuse. These rules keep it testable and predictable (ADR-001).

## 1. Building blocks and where they go

| GetX feature | Use it for | Don't use it for |
|---|---|---|
| `GetxService` (`permanent: true`) | App-lifetime services: session, connectivity, sync engine, permissions, server clock | Screen state |
| `GetxController` | One screen (or one tightly scoped widget tree) | Cross-screen global state, network code |
| `Bindings` per `GetPage` | Registering controller + its repositories with `Get.lazyPut` | Registering permanent services |
| `Rx<T>` / `.obs` | Controller state fields | Large mutable objects mutated in place |
| `Obx` | Small, leaf-level reactive widgets | Wrapping whole screens |
| `GetView<C>` | Every screen | — |
| Workers (`debounce`, `ever`, `interval`) | Search-as-you-type, reacting to a filter | Business rules |
| `GetMiddleware` | Auth redirect, shell selection, flavor/role compatibility (UX only) | Security |
| `Get.find` | In bindings/controllers via constructor injection | Inside widgets' `build` (use `controller` from `GetView`) |

## 2. Screen state: one sealed `ViewState`

```dart
// core/domain/view_state.dart
sealed class ViewState<T> { const ViewState(); }
final class Loading<T> extends ViewState<T> { const Loading(); }
final class Empty<T> extends ViewState<T> { const Empty(); }
final class Success<T> extends ViewState<T> {
  const Success(this.data, {this.isRefreshing = false, this.staleSince});
  final T data; final bool isRefreshing; final DateTime? staleSince; // offline cache age
}
final class Failure<T> extends ViewState<T> { const Failure(this.failure); final AppFailure failure; }
final class Offline<T> extends ViewState<T> { const Offline(); }            // nothing cached
final class Forbidden<T> extends ViewState<T> { const Forbidden(); }
```

`KStateView<T>` (design system) renders every case consistently; screens provide only the success builder and, optionally, a custom empty state. This guarantees the brief's required states on every screen.

## 3. Controller template

```dart
class DefectDetailController extends GetxController {
  DefectDetailController(this._defects, this._permissions, this._defectId);

  final DefectRepository _defects;
  final PermissionService _permissions;
  final String _defectId;

  final state = Rx<ViewState<Defect>>(const Loading());
  final effects = UiEffectBus();                 // one-shot UI events
  final isSubmitting = false.obs;
  StreamSubscription<Defect?>? _sub;

  List<DefectAction> get allowedActions => switch (state.value) {
        Success(:final data) => DefectStateMachine.allowedActions(
            data, _permissions.forProject(data.projectId)),
        _ => const [],
      };

  @override
  void onInit() {
    super.onInit();
    _sub = _defects.watch(_defectId).listen(
      (d) => state.value = d == null ? const Empty() : Success(d),
      onError: (Object e) => state.value = const Failure(StorageFailure('watch')),
    );
    _defects.refresh(_defectId); // best-effort pull; local stream updates UI
  }

  Future<void> verify() async {
    if (isSubmitting.value) return;              // double-tap guard
    isSubmitting.value = true;
    final result = await _defects.transition(_defectId, DefectAction.verify);
    isSubmitting.value = false;
    switch (result) {
      case Ok(): effects.emit(const ShowMessage(MessageKey.repairVerified));
      case Err(:final failure): effects.emit(ShowFailure(failure));
    }
  }

  @override
  void onClose() { _sub?.cancel(); super.onClose(); }
}
```

## 4. One-shot UI effects (no `Get.snackbar` in controllers)

```dart
sealed class UiEffect { const UiEffect(); }
final class ShowMessage extends UiEffect { const ShowMessage(this.key); final MessageKey key; }
final class ShowFailure extends UiEffect { const ShowFailure(this.failure); final AppFailure failure; }
final class NavigateTo extends UiEffect { const NavigateTo(this.route, {this.args}); final String route; final Object? args; }
final class ConfirmRequest extends UiEffect { /* dialog spec + completer */ }
```

`UiEffectBus` wraps a broadcast `StreamController<UiEffect>`. A `KEffectListener` widget in each view subscribes in `initState`, renders snackbars/dialogs/navigation with the current `BuildContext`, and unsubscribes in `dispose`. Controllers stay free of `BuildContext` and are trivially unit-testable (assert emitted effects).

## 5. Bindings and lifetimes

```dart
class DefectDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DefectRepository>(() => DefectRepositoryImpl(
          local: Get.find(), remote: Get.find(), outbox: Get.find()), fenix: true);
    Get.lazyPut(() => DefectDetailController(
          Get.find(), Get.find(), Get.parameters['id']!));
  }
}
```

- Repositories: `lazyPut(..., fenix: true)` — recreated if disposed, shared while alive.
- Controllers: created by the route's binding and disposed when the route is removed (`SmartManagement.full`, the default). Don't use `permanent: true` for controllers.
- Shell tabs: each tab's controller is registered by the shell binding with a `tag` per tab to keep state while switching tabs.
- On sign-out or organization switch: `SessionService` closes the DB, then `Get.deleteAll(force: false)` for non-permanent instances and navigates to `/splash` — no stale controller can show another tenant's data.

## 6. Reactive data flow from the local DB

Offline-capable lists bind to drift streams:

```
drift query (watch) ──▶ repository maps rows → entities ──▶ controller assigns ViewState ──▶ Obx rebuilds tile list
outbox/sync engine updates sync_status ─┘ (same stream emits again → badge changes)
```

There is no manual "refresh UI after sync" code: the sync engine writes to the DB, and the streams update every open screen.

## 7. Forms

- `TextEditingController`s live in the controller, disposed in `onClose`.
- Validation: pure functions in the domain (`DefectDraftValidator.validate(draft) → Map<field, errorKey>`), run on submit and per field after first submit attempt; server `VALIDATION_FAILED.details` are mapped onto the same field keys.
- Submit buttons show progress and are disabled while `isSubmitting` (double-submit guard + idempotency key).

## 8. Anti-patterns (rejected in review)

1. `Get.put` inside `build`, or `Get.find` in a widget that is not a `GetView`.
2. `Obx` around a whole `Scaffold`.
3. `RxList` mutated from multiple places; instead assign a new immutable list.
4. Booleans like `isLoading`, `hasError`, `isEmpty` side by side instead of `ViewState`.
5. `Get.context!`, `Get.snackbar`, `Get.dialog`, `Get.toNamed` inside controllers or repositories.
6. Business rules in middleware or widgets.
7. Global controllers used as a data cache across screens (use repositories + DB streams).
8. Silent `catch (_) {}`.

## 9. Testing GetX code

```dart
setUp(() => Get.testMode = true);
tearDown(Get.reset);

test('verify emits success message and calls transition once', () async {
  final repo = MockDefectRepository();
  when(() => repo.watch(any())).thenAnswer((_) => Stream.value(fixtureDefect(status: DefectStatus.readyForVerification)));
  when(() => repo.refresh(any())).thenAnswer((_) async => const Ok(null));
  when(() => repo.transition(any(), DefectAction.verify)).thenAnswer((_) async => const Ok(null));

  final c = DefectDetailController(repo, FakePermissions.inspector(), 'd1')..onInit();
  final effects = <UiEffect>[]; c.effects.stream.listen(effects.add);

  final first = c.verify();
  final second = c.verify();          // double tap while the first is in flight
  await Future.wait([first, second]);
  await pumpEventQueue();

  verify(() => repo.transition('d1', DefectAction.verify)).called(1);
  expect(effects.single, isA<ShowMessage>());
});
```

Widget tests pump `GetMaterialApp` with the screen's binding replaced by a test binding that injects fakes.
