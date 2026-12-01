import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../tokens/k_colors.dart';
import '../tokens/k_spacing.dart';
import '../tokens/k_typography.dart';

/// Displays SLA time remaining or overdue duration with tabular figures.
class SlaCountdown extends StatelessWidget {
  const SlaCountdown({
    super.key,
    required this.deadline,
    required this.now,
    this.overduePrefix = 'Overdue',
    this.duePrefix = 'Due in',
  });

  final DateTime deadline;
  final DateTime now;
  final String overduePrefix;
  final String duePrefix;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final diff = deadline.difference(now);
    final isOverdue = diff.isNegative;
    final absDiff = diff.abs();

    final formatted = absDiff.inDays >= 1
        ? '${absDiff.inDays}d ${absDiff.inHours % 24}h'
        : '${absDiff.inHours}h ${absDiff.inMinutes % 60}m';

    final fg = isOverdue
        ? colors.dangerText
        : (absDiff.inHours < 12 ? colors.warningText : colors.textSecondary);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isOverdue ? LucideIcons.alertCircle : LucideIcons.clock,
          size: 14,
          color: fg,
        ),
        const SizedBox(width: KSpacing.s4),
        Text(
          isOverdue ? '$overduePrefix $formatted' : '$duePrefix $formatted',
          style: type.caption.copyWith(
            color: fg,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
