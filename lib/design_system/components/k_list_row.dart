import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../tokens/k_colors.dart';
import '../tokens/k_spacing.dart';
import '../tokens/k_typography.dart';

/// Standard list row (`COMPONENT_GUIDELINES.md` §4).
///
/// Minimum height 56 dp, whole row tappable, max 2-line title.
class KListRow extends StatelessWidget {
  const KListRow({
    super.key,
    required this.title,
    this.supporting,
    this.leading,
    this.trailing,
    this.onTap,
    this.showChevron = false,
  });

  final String title;
  final String? supporting;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;

    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: KHeights.listRowMin),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: KSpacing.s16,
            vertical: KSpacing.s12,
          ),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: KSpacing.s12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: type.bodyLarge,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (supporting != null) ...[
                      const SizedBox(height: KSpacing.s4),
                      Text(
                        supporting!,
                        style: type.body.copyWith(color: colors.textSecondary),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: KSpacing.s12),
                trailing!,
              ],
              if (showChevron) ...[
                const SizedBox(width: KSpacing.s8),
                ExcludeSemantics(
                  child: Icon(
                    LucideIcons.chevronRight,
                    size: 20,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      ),
    );
  }
}
