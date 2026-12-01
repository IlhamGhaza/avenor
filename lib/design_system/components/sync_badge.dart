import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/domain/enums.dart';
import '../tokens/k_colors.dart';
import '../tokens/k_spacing.dart';
import '../tokens/k_typography.dart';

/// Sync status indicator (`DESIGN_SYSTEM.md` §3).
///
/// Hidden in list rows when [state] is [SyncState.synced] and
/// [hideWhenSynced] is `true`.
class SyncBadge extends StatefulWidget {
  const SyncBadge({
    super.key,
    required this.state,
    required this.label,
    this.hideWhenSynced = false,
    this.onTap,
  });

  final SyncState state;
  final String label;
  final bool hideWhenSynced;
  final VoidCallback? onTap;

  @override
  State<SyncBadge> createState() => _SyncBadgeState();
}

class _SyncBadgeState extends State<SyncBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;

  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _updateSpin();
  }

  @override
  void didUpdateWidget(covariant SyncBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _updateSpin();
    }
  }

  void _updateSpin() {
    if (widget.state == SyncState.syncing && !_reduceMotion) {
      if (!_spinController.isAnimating) {
        _spinController.repeat();
      }
    } else {
      _spinController.stop();
    }
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.hideWhenSynced && widget.state == SyncState.synced) {
      return const SizedBox.shrink();
    }

    final colors = context.kColors;
    final type = context.kType;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final (icon, color) = switch (widget.state) {
      SyncState.localOnly => (LucideIcons.smartphone, colors.textSecondary),
      SyncState.pending => (LucideIcons.cloudUpload, colors.warningText),
      SyncState.syncing => (LucideIcons.refreshCw, colors.infoText),
      SyncState.synced => (LucideIcons.cloudCheck, colors.successText),
      SyncState.failed => (LucideIcons.cloudAlert, colors.dangerText),
      SyncState.conflict => (LucideIcons.gitCompare, colors.dangerText),
    };

    Widget iconWidget = ExcludeSemantics(
      child: Icon(icon, size: 16, color: color),
    );

    if (widget.state == SyncState.syncing && !reduceMotion) {
      iconWidget = RepaintBoundary(
        child: RotationTransition(
          turns: _spinController,
          child: iconWidget,
        ),
      );
    }

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        iconWidget,
        const SizedBox(width: KSpacing.s4),
        Flexible(
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: type.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );

    if (widget.onTap == null) {
      return Semantics(label: widget.label, child: content);
    }

    return Semantics(
      button: true,
      label: widget.label,
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: KRadii.xsAll,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: KHeights.touchMin,
            minWidth: KHeights.touchMin,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: KSpacing.s4),
            child: Center(widthFactor: 1, child: content),
          ),
        ),
      ),
    );
  }
}
