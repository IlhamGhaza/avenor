import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/domain/enums.dart';
import '../tokens/k_colors.dart';
import '../tokens/k_spacing.dart';
import '../tokens/k_typography.dart';

/// Defect severity badge: shape icon + label + color (`DESIGN_SYSTEM.md` §2.3).
class SeverityBadge extends StatelessWidget {
  const SeverityBadge({
    super.key,
    required this.severity,
    required this.label,
  });

  final DefectSeverity severity;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;

    final (color, icon, bg) = switch (severity) {
      DefectSeverity.critical => (
          colors.severityCritical,
          LucideIcons.octagonAlert,
          colors.dangerTint,
        ),
      DefectSeverity.major => (
          colors.severityMajor,
          LucideIcons.triangleAlert,
          colors.warningTint,
        ),
      DefectSeverity.minor => (
          colors.severityMinor,
          LucideIcons.circleAlert,
          colors.warningTint,
        ),
      DefectSeverity.cosmetic => (
          colors.severityCosmetic,
          LucideIcons.diamond,
          colors.surfaceSecondary,
        ),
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
            ExcludeSemantics(child: Icon(icon, size: 16, color: color)),
            const SizedBox(width: KSpacing.s4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.caption.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
