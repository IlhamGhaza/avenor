import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tokens/k_colors.dart';
import '../tokens/k_spacing.dart';
import '../tokens/k_typography.dart';

/// AVENOR signature measuring-tape progress ruler (`DESIGN_SYSTEM.md` §1,
/// `COMPONENT_GUIDELINES.md` §4).
///
/// Used for checklist progress, SLA time-to-deadline, and handover readiness.
class KProgressRuler extends StatelessWidget {
  const KProgressRuler({
    super.key,
    required this.current,
    required this.total,
    required this.summaryLabel,
    required this.semanticsLabel,
    this.isOverdue = false,
  });

  final int current;
  final int total;
  final String summaryLabel;
  final String semanticsLabel;
  final bool isOverdue;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final progress = total <= 0 ? 0.0 : (current / total).clamp(0.0, 1.0);
    final markerColor = isOverdue ? colors.dangerText : colors.selectedIndicator;

    return Semantics(
      label: semanticsLabel,
      value: '${(progress * 100).round()}%',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 20,
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _RulerPainter(
                    progress: progress,
                    tickCount: total.clamp(10, 40),
                    tickColor: colors.controlBorder,
                    baselineColor: colors.divider,
                    markerColor: markerColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: KSpacing.s4),
            Text(
              summaryLabel,
              style: type.caption.tabular.copyWith(
                color: isOverdue ? colors.dangerText : colors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RulerPainter extends CustomPainter {
  const _RulerPainter({
    required this.progress,
    required this.tickCount,
    required this.tickColor,
    required this.baselineColor,
    required this.markerColor,
  });

  final double progress;
  final int tickCount;
  final Color tickColor;
  final Color baselineColor;
  final Color markerColor;

  @override
  void paint(Canvas canvas, Size size) {
    final baselineY = size.height * 0.65;
    final basePaint = Paint()
      ..color = baselineColor
      ..strokeWidth = 1.5;

    canvas.drawLine(
      Offset(0, baselineY),
      Offset(size.width, baselineY),
      basePaint,
    );

    final tickPaint = Paint()
      ..color = tickColor
      ..strokeWidth = 1.25;

    for (var i = 0; i <= tickCount; i++) {
      final x = (i / tickCount) * size.width;
      final isMajor = i % 5 == 0;
      final tickTop = isMajor ? baselineY - 9 : baselineY - 5;
      canvas.drawLine(Offset(x, tickTop), Offset(x, baselineY), tickPaint);
    }

    final markerX = (progress * size.width)
        .clamp(4.0, math.max(4.0, size.width - 4.0))
        .toDouble();
    final activePaint = Paint()
      ..color = markerColor
      ..strokeWidth = 2.5;
    canvas.drawLine(
      Offset(0, baselineY),
      Offset(markerX, baselineY),
      activePaint,
    );

    final triangle = Path()
      ..moveTo(markerX, baselineY + 2)
      ..lineTo(markerX - 5, size.height)
      ..lineTo(markerX + 5, size.height)
      ..close();
    canvas.drawPath(triangle, Paint()..color = markerColor);
  }

  @override
  bool shouldRepaint(covariant _RulerPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.tickCount != tickCount ||
        oldDelegate.tickColor != tickColor ||
        oldDelegate.baselineColor != baselineColor ||
        oldDelegate.markerColor != markerColor;
  }
}
