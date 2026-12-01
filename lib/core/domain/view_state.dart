import 'app_failure.dart';

/// Explicit sealed screen state rendered by `KStateView<T>` (ADR-001).
sealed class ViewState<T> {
  const ViewState();
}

final class Loading<T> extends ViewState<T> {
  const Loading();
}

final class Empty<T> extends ViewState<T> {
  const Empty();
}

final class Success<T> extends ViewState<T> {
  const Success(this.data, {this.isRefreshing = false, this.staleSince});

  final T data;
  final bool isRefreshing;
  final DateTime? staleSince;
}

final class Failure<T> extends ViewState<T> {
  const Failure(this.failure);

  final AppFailure failure;
}

final class Offline<T> extends ViewState<T> {
  const Offline();
}

final class Forbidden<T> extends ViewState<T> {
  const Forbidden();
}
