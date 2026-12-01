import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/domain/app_failure.dart';
import '../../core/domain/ui_effect.dart';
import 'k_button.dart';

/// Subscribes to a [UiEffectBus] and renders snackbars/dialogs/navigation using
/// the current [BuildContext] (`STATE_MANAGEMENT_GETX.md` §4).
class KEffectListener extends StatefulWidget {
  const KEffectListener({
    super.key,
    required this.bus,
    required this.child,
    this.messageMapper,
    this.failureMapper,
    this.onNavigate,
    this.cancelLabel = 'Cancel',
  });

  final UiEffectBus bus;
  final Widget child;
  final String Function(MessageKey key)? messageMapper;
  final String Function(AppFailure failure)? failureMapper;
  final void Function(String route, Object? args)? onNavigate;
  final String cancelLabel;

  @override
  State<KEffectListener> createState() => _KEffectListenerState();
}

class _KEffectListenerState extends State<KEffectListener> {
  StreamSubscription<UiEffect>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = widget.bus.stream.listen(_handleEffect);
  }

  @override
  void didUpdateWidget(covariant KEffectListener oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bus != widget.bus) {
      unawaited(_sub?.cancel());
      _sub = widget.bus.stream.listen(_handleEffect);
    }
  }

  Future<void> _handleEffect(UiEffect effect) async {
    if (!mounted) return;
    switch (effect) {
      case ShowMessage(:final key):
        final text = widget.messageMapper?.call(key) ?? key.name;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(text), duration: const Duration(seconds: 4)),
        );
      case ShowFailure(:final failure):
        final text = widget.failureMapper?.call(failure) ??
            'Something went wrong. Try again.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(text), duration: const Duration(seconds: 4)),
        );
      case NavigateTo(:final route, :final args):
        widget.onNavigate?.call(route, args);
      case ConfirmRequest():
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(effect.title),
            content: Text(effect.body),
            actions: [
              KButton(
                label: widget.cancelLabel,
                variant: KButtonVariant.tertiary,
                isCompact: true,
                onPressed: () => Navigator.of(ctx).pop(false),
              ),
              KButton(
                label: effect.confirmLabel,
                variant: effect.isDestructive
                    ? KButtonVariant.destructive
                    : KButtonVariant.primary,
                isCompact: true,
                onPressed: () => Navigator.of(ctx).pop(true),
              ),
            ],
          ),
        );
        if (!effect.completer.isCompleted) {
          effect.completer.complete(confirmed ?? false);
        }
    }
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
