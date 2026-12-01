import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/domain/app_failure.dart';
import '../../core/domain/view_state.dart';
import '../tokens/k_colors.dart';
import '../tokens/k_spacing.dart';
import 'empty_state.dart';

/// Default copy bundle for [KStateView] non-success states.
final class KStateMessages {
  const KStateMessages({
    this.emptyHeadline = 'Nothing here yet',
    this.emptyMessage = 'Items will appear here once added.',
    this.errorHeadline = 'Could not load data',
    this.retryLabel = 'Try again',
    this.offlineHeadline = 'You are offline',
    this.offlineMessage = 'Connect to the internet to load this screen.',
    this.forbiddenHeadline = 'Access restricted',
    this.forbiddenMessage = 'You do not have permission to view this item.',
  });

  final String emptyHeadline;
  final String emptyMessage;
  final String errorHeadline;
  final String retryLabel;
  final String offlineHeadline;
  final String offlineMessage;
  final String forbiddenHeadline;
  final String forbiddenMessage;
}

/// Renders every sealed [ViewState<T>] case consistently (`STATE_MANAGEMENT_GETX.md` §2).
class KStateView<T> extends StatelessWidget {
  const KStateView({
    super.key,
    required this.state,
    required this.builder,
    this.loadingBuilder,
    this.emptyBuilder,
    this.onRetry,
    this.failureMessageMapper,
    this.messages = const KStateMessages(),
  });

  final ViewState<T> state;
  final Widget Function(BuildContext context, T data) builder;
  final WidgetBuilder? loadingBuilder;
  final WidgetBuilder? emptyBuilder;
  final VoidCallback? onRetry;
  final String Function(AppFailure failure)? failureMessageMapper;
  final KStateMessages messages;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      Loading() => loadingBuilder?.call(context) ?? const _DefaultSkeleton(),
      Empty() =>
        emptyBuilder?.call(context) ??
            EmptyState(
              icon: LucideIcons.inbox,
              headline: messages.emptyHeadline,
              message: messages.emptyMessage,
            ),
      Offline() => EmptyState(
          icon: LucideIcons.wifiOff,
          headline: messages.offlineHeadline,
          message: messages.offlineMessage,
          actionLabel: onRetry != null ? messages.retryLabel : null,
          onAction: onRetry,
        ),
      Forbidden() => EmptyState(
          icon: LucideIcons.shieldAlert,
          headline: messages.forbiddenHeadline,
          message: messages.forbiddenMessage,
        ),
      Failure(:final failure) => EmptyState(
          icon: LucideIcons.circleAlert,
          headline: messages.errorHeadline,
          message: failureMessageMapper?.call(failure) ??
              'Check your connection and try again.',
          actionLabel: onRetry != null ? messages.retryLabel : null,
          onAction: onRetry,
        ),
      Success(:final data) => builder(context, data),
    };
  }
}

class _DefaultSkeleton extends StatelessWidget {
  const _DefaultSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    return Padding(
      padding: const EdgeInsets.all(KSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < 4; i++) ...[
            Container(
              height: 64,
              decoration: BoxDecoration(
                color: colors.surfaceSecondary,
                borderRadius: KRadii.mdAll,
              ),
            ),
            const SizedBox(height: KSpacing.s12),
          ],
        ],
      ),
    );
  }
}
