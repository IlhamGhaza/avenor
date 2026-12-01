import 'package:flutter/material.dart';

import '../tokens/k_colors.dart';
import '../tokens/k_spacing.dart';
import '../tokens/k_typography.dart';

/// Subtle environment indicator shown on `dev` and `staging` builds (M0-01).
class EnvRibbon extends StatelessWidget {
  const EnvRibbon({
    super.key,
    required this.label,
    required this.child,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (label.isEmpty) return child;
    final colors = context.kColors;
    final type = context.kType;

    return Stack(
      children: [
        child,
        Positioned(
          top: 0,
          right: 0,
          child: IgnorePointer(
            child: SafeArea(
              child: Container(
                margin: const EdgeInsets.only(right: KSpacing.s8, top: KSpacing.s4),
                padding: const EdgeInsets.symmetric(
                  horizontal: KSpacing.s8,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: colors.structural,
                  borderRadius: KRadii.xsAll,
                ),
                child: Text(
                  label,
                  style: type.caption.copyWith(
                    color: colors.background,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
