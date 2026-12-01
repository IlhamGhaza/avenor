import 'package:flutter/material.dart';

import '../../core/domain/enums.dart';
import '../tokens/k_colors.dart';
import '../tokens/k_spacing.dart';
import '../tokens/k_typography.dart';

/// Status chip with Lucide icon + label + tint (`COMPONENT_GUIDELINES.md` §4).
///
/// Never conveys status by color alone.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    required this.icon,
    this.tone = KStatusTone.neutral,
  });

  final String label;
  final IconData icon;
  final KStatusTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;

    final (fg, bg) = switch (tone) {
      KStatusTone.success => (colors.successText, colors.successTint),
      KStatusTone.warning => (colors.warningText, colors.warningTint),
      KStatusTone.danger => (colors.dangerText, colors.dangerTint),
      KStatusTone.info => (colors.infoText, colors.infoTint),
      KStatusTone.neutral => (colors.textSecondary, colors.surfaceSecondary),
    };

    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: KSpacing.s8,
          vertical: KSpacing.s4,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: KRadii.xsAll,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(child: Icon(icon, size: 16, color: fg)),
            const SizedBox(width: KSpacing.s4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.caption.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
