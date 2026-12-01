import 'package:flutter/material.dart';

import '../tokens/k_colors.dart';
import '../tokens/k_spacing.dart';
import '../tokens/k_typography.dart';
import 'k_button.dart';

/// Empty, offline, error, or forbidden placeholder (`COMPONENT_GUIDELINES.md` §4).
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.headline,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String headline;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(KSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Icon(icon, size: 48, color: colors.textSecondary),
              ),
              const SizedBox(height: KSpacing.s16),
              Text(
                headline,
                style: type.h2,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: KSpacing.s8),
              Text(
                message,
                style: type.body.copyWith(color: colors.textSecondary),
                textAlign: TextAlign.center,
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: KSpacing.s24),
                KButton(
                  label: actionLabel!,
                  onPressed: onAction,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
