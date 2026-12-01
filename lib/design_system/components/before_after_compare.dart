import 'package:flutter/material.dart';

import '../layout/window_size.dart';
import '../tokens/k_colors.dart';
import '../tokens/k_spacing.dart';
import '../tokens/k_typography.dart';

/// Side-by-side on Medium+/Expanded, stacked on Compact (`M1-16`).
class BeforeAfterCompare extends StatelessWidget {
  const BeforeAfterCompare({
    super.key,
    required this.before,
    required this.after,
    this.beforeLabel = 'Before',
    this.afterLabel = 'After',
  });

  final Widget before;
  final Widget after;
  final String beforeLabel;
  final String afterLabel;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = windowSizeOf(constraints);
        final sideBySide = size != WindowSize.compact;
        if (sideBySide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _Pane(label: beforeLabel, child: before)),
              const SizedBox(width: KSpacing.s16),
              Expanded(child: _Pane(label: afterLabel, child: after)),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Pane(label: beforeLabel, child: before),
            const SizedBox(height: KSpacing.s12),
            _Pane(label: afterLabel, child: after),
          ],
        );
      },
    );
  }
}

class _Pane extends StatelessWidget {
  const _Pane({required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    return Container(
      padding: const EdgeInsets.all(KSpacing.s12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: KRadii.mdAll,
        border: Border.all(color: colors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: type.label.copyWith(color: colors.textSecondary)),
          const SizedBox(height: KSpacing.s8),
          child,
        ],
      ),
    );
  }
}
