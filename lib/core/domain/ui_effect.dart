import 'dart:async';

import 'app_failure.dart';

/// Semantic message keys emitted by controllers and mapped to l10n in views.
enum MessageKey {
  savedOnPhone,
  syncCompleted,
  inspectionSubmitted,
  repairVerified,
  repairRejected,
  handoverOpened,
  handoverApproved,
  handoverAccepted,
  handoverRejected,
  handoverResumed,
  documentReady,
  documentDownloaded,
  actionFailed,
}

/// One-shot UI events emitted by controllers (`STATE_MANAGEMENT_GETX.md` §4).
sealed class UiEffect {
  const UiEffect();
}

final class ShowMessage extends UiEffect {
  const ShowMessage(this.key);

  final MessageKey key;
}

final class ShowFailure extends UiEffect {
  const ShowFailure(this.failure);

  final AppFailure failure;
}

final class NavigateTo extends UiEffect {
  const NavigateTo(this.route, {this.args});

  final String route;
  final Object? args;
}

final class ConfirmRequest extends UiEffect {
  ConfirmRequest({
    required this.title,
    required this.body,
    required this.confirmLabel,
    required this.completer,
    this.isDestructive = false,
  });

  final String title;
  final String body;
  final String confirmLabel;
  final bool isDestructive;
  final Completer<bool> completer;
}

/// Broadcast bus for one-shot [UiEffect]s.
class UiEffectBus {
  final _controller = StreamController<UiEffect>.broadcast();

  Stream<UiEffect> get stream => _controller.stream;

  void emit(UiEffect effect) {
    if (!_controller.isClosed) {
      _controller.add(effect);
    }
  }

  Future<void> dispose() => _controller.close();
}
