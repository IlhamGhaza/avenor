import 'package:flutter/material.dart';

import '../tokens/k_colors.dart';
import '../tokens/k_spacing.dart';
import '../tokens/k_typography.dart';

enum KButtonVariant { primary, secondary, tertiary, destructive }

/// AVENOR button (`COMPONENT_GUIDELINES.md` §2).
///
/// Heights: 48 dp (compact) / 52 dp (primary). Loading preserves width.
class KButton extends StatelessWidget {
  const KButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = KButtonVariant.primary,
    this.isLoading = false,
    this.isCompact = false,
    this.fullWidth = false,
    this.icon,
    this.disabledReason,
  });

  final String label;
  final VoidCallback? onPressed;
  final KButtonVariant variant;
  final bool isLoading;
  final bool isCompact;
  final bool fullWidth;
  final IconData? icon;
  final String? disabledReason;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final height = isCompact ? KHeights.buttonCompact : KHeights.buttonPrimary;
    final effectiveOnPressed = isLoading ? null : onPressed;

    final (bg, fg, border) = switch (variant) {
      KButtonVariant.primary => (
          colors.primaryAction,
          colors.onPrimaryAction,
          BorderSide.none,
        ),
      KButtonVariant.secondary => (
          colors.surface,
          colors.textPrimary,
          BorderSide(color: colors.structural, width: 1),
        ),
      KButtonVariant.tertiary => (
          KColors.transparent,
          colors.textPrimary,
          BorderSide.none,
        ),
      KButtonVariant.destructive => (
          colors.dangerText,
          colors.onPrimaryAction,
          BorderSide.none,
        ),
    };

    final child = Stack(
      alignment: Alignment.center,
      children: [
        Opacity(
          opacity: isLoading ? 0 : 1,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18),
                const SizedBox(width: KSpacing.s8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        if (isLoading)
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          ),
      ],
    );

    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(fullWidth ? double.infinity : 64, height),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: KSpacing.s16, vertical: KSpacing.s12),
      ),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: KRadii.smAll),
      ),
      textStyle: WidgetStatePropertyAll(type.label),
      elevation: const WidgetStatePropertyAll(0),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return variant == KButtonVariant.tertiary
              ? KColors.transparent
              : colors.surfaceSecondary;
        }
        if (states.contains(WidgetState.pressed) &&
            variant == KButtonVariant.primary) {
          return colors.primaryActionPressed;
        }
        return bg;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return colors.textSecondary;
        }
        return fg;
      }),
      side: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled) &&
            variant == KButtonVariant.secondary) {
          return BorderSide(color: colors.divider);
        }
        return border;
      }),
    );

    final button = Semantics(
      button: true,
      enabled: effectiveOnPressed != null,
      label: label,
      child: TextButton(
        onPressed: effectiveOnPressed,
        style: style,
        child: child,
      ),
    );

    if (disabledReason == null || onPressed != null) {
      return button;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          fullWidth ? CrossAxisAlignment.stretch : CrossAxisAlignment.start,
      children: [
        button,
        const SizedBox(height: KSpacing.s4),
        Text(disabledReason!, style: type.caption),
      ],
    );
  }
}
