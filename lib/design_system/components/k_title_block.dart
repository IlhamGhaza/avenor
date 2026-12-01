import 'package:flutter/material.dart';

import '../tokens/k_colors.dart';
import '../tokens/k_spacing.dart';
import '../tokens/k_typography.dart';

/// Drawing-style title block (`DESIGN_SYSTEM.md` §1, `COMPONENT_GUIDELINES.md` §4).
class KTitleBlock extends StatelessWidget {
  const KTitleBlock({
    super.key,
    required this.code,
    required this.locationLine,
    this.status,
    this.ruler,
  });

  final String code;
  final String locationLine;
  final Widget? status;
  final Widget? ruler;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                code,
                style: type.h1.tabular,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (status != null) ...[
              const SizedBox(width: KSpacing.s8),
              status!,
            ],
          ],
        ),
        const SizedBox(height: KSpacing.s4),
        Text(
          locationLine,
          style: type.body.copyWith(color: colors.textSecondary),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (ruler != null) ...[
          const SizedBox(height: KSpacing.s12),
          ruler!,
        ],
      ],
    );
  }
}
