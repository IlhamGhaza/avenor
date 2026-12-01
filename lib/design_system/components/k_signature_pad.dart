import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../tokens/k_colors.dart';
import '../tokens/k_spacing.dart';
import '../tokens/k_typography.dart';
import 'k_button.dart';

/// Controller managing vector signature strokes and PNG export (`M3-02`).
class KSignatureController extends ChangeNotifier {
  final List<List<Offset>> _strokes = [];
  Size _canvasSize = const Size(320, 180);

  List<List<Offset>> get strokes => List.unmodifiable(_strokes);

  bool get isEmpty => _strokes.every((s) => s.isEmpty);
  bool get hasSignature => !isEmpty;
  bool get canUndo => _strokes.isNotEmpty;

  void updateCanvasSize(Size size) {
    if (size.width > 0 && size.height > 0) {
      _canvasSize = size;
    }
  }

  void startStroke(Offset point) {
    _strokes.add([point]);
    notifyListeners();
  }

  void appendPoint(Offset point) {
    if (_strokes.isEmpty) {
      _strokes.add([point]);
    } else {
      _strokes.last.add(point);
    }
    notifyListeners();
  }

  void undo() {
    if (_strokes.isEmpty) return;
    _strokes.removeLast();
    notifyListeners();
  }

  void clear() {
    if (_strokes.isEmpty) return;
    _strokes.clear();
    notifyListeners();
  }

  /// Renders strokes into a compact PNG (≤ 200 KB per `avenor-be` contract).
  Future<Uint8List?> exportPngBytes({
    int targetWidth = 640,
    int targetHeight = 260,
    Color? strokeColor,
    Color? backgroundColor,
  }) async {
    if (isEmpty) return null;

    final resolvedStroke = strokeColor ?? KColors.light.textPrimary;
    final resolvedBg = backgroundColor ?? KColors.light.surface;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder,
      Rect.fromLTWH(0, 0, targetWidth.toDouble(), targetHeight.toDouble()),
    );

    canvas.drawRect(
      Rect.fromLTWH(0, 0, targetWidth.toDouble(), targetHeight.toDouble()),
      Paint()..color = resolvedBg,
    );

    final sx = _canvasSize.width > 0 ? targetWidth / _canvasSize.width : 1.0;
    final sy = _canvasSize.height > 0 ? targetHeight / _canvasSize.height : 1.0;

    final paint = Paint()
      ..color = resolvedStroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in _strokes) {
      if (stroke.isEmpty) continue;
      if (stroke.length == 1) {
        canvas.drawCircle(
          Offset(stroke.first.dx * sx, stroke.first.dy * sy),
          1.8,
          paint..style = PaintingStyle.fill,
        );
        paint.style = PaintingStyle.stroke;
        continue;
      }
      final path = Path()
        ..moveTo(stroke.first.dx * sx, stroke.first.dy * sy);
      for (var i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx * sx, stroke[i].dy * sy);
      }
      canvas.drawPath(path, paint);
    }

    final picture = recorder.endRecording();
    final image = await picture.toImage(targetWidth, targetHeight);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (byteData == null) return null;
    return byteData.buffer.asUint8List();
  }

  Future<String?> exportPngBase64({
    int targetWidth = 640,
    int targetHeight = 260,
    Color? strokeColor,
    Color? backgroundColor,
  }) async {
    final bytes = await exportPngBytes(
      targetWidth: targetWidth,
      targetHeight: targetHeight,
      strokeColor: strokeColor,
      backgroundColor: backgroundColor,
    );
    if (bytes == null) return null;
    return base64Encode(bytes);
  }
}

/// Drawn signature capture surface (`COMPONENT_GUIDELINES.md` §3, `US-HND-02`, `A-20`).
///
/// Always labelled "Signature" (never "certified electronic signature"),
/// displays signer identity + document context above the pad, and disables
/// input with an explicit explanation when offline (`A-09`).
class KSignaturePad extends StatelessWidget {
  const KSignaturePad({
    super.key,
    required this.controller,
    required this.signerName,
    this.documentContext,
    this.isOnline = true,
    this.height = 200,
    this.label = 'Signature',
    this.offlineMessage = 'Connect to the internet to sign',
  });

  final KSignatureController controller;
  final String signerName;
  final String? documentContext;
  final bool isOnline;
  final double height;
  final String label;
  final String offlineMessage;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(LucideIcons.penTool, size: 18, color: colors.structural),
                const SizedBox(width: KSpacing.s8),
                Text(
                  label,
                  style: type.h3.copyWith(color: colors.textPrimary),
                ),
              ],
            ),
            const SizedBox(height: KSpacing.s4),
            Text(
              signerName,
              style: type.body.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (documentContext != null && documentContext!.isNotEmpty) ...[
              const SizedBox(height: KSpacing.s4),
              Text(
                documentContext!,
                style: type.caption.copyWith(color: colors.textSecondary),
              ),
            ],
            const SizedBox(height: KSpacing.s12),
            if (!isOnline) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(KSpacing.s12),
                decoration: BoxDecoration(
                  color: colors.warningTint,
                  borderRadius: KRadii.smAll,
                  border: Border.all(color: colors.warningText),
                ),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.wifiOff,
                      size: 16,
                      color: colors.warningText,
                    ),
                    const SizedBox(width: KSpacing.s8),
                    Expanded(
                      child: Text(
                        offlineMessage,
                        style: type.caption.copyWith(color: colors.warningText),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: KSpacing.s12),
            ],
            Semantics(
              label: '$label drawing pad for $signerName',
              enabled: isOnline,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth.isFinite
                      ? constraints.maxWidth
                      : 320.0;
                  controller.updateCanvasSize(Size(width, height));
                  return IgnorePointer(
                    ignoring: !isOnline,
                    child: Opacity(
                      opacity: isOnline ? 1.0 : 0.55,
                      child: Container(
                        height: height,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: KRadii.mdAll,
                          border: Border.all(
                            color: controller.hasSignature
                                ? colors.primaryAction
                                : colors.controlBorder,
                            width: controller.hasSignature ? 1.5 : 1.0,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: RepaintBoundary(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onPanStart: (details) => controller
                                      .startStroke(details.localPosition),
                                  onPanUpdate: (details) => controller
                                      .appendPoint(details.localPosition),
                                  child: CustomPaint(
                                    painter: _SignaturePainter(
                                      strokes: controller.strokes,
                                      strokeColor: colors.textPrimary,
                                      guideColor: colors.divider,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (controller.isEmpty)
                              IgnorePointer(
                                child: Center(
                                  child: Text(
                                    isOnline
                                        ? 'Draw your signature here'
                                        : offlineMessage,
                                    style: type.caption.copyWith(
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: KSpacing.s12),
            Row(
              children: [
                KButton(
                  label: 'Undo',
                  icon: LucideIcons.undo2,
                  variant: KButtonVariant.secondary,
                  isCompact: true,
                  onPressed: isOnline && controller.canUndo
                      ? controller.undo
                      : null,
                ),
                const SizedBox(width: KSpacing.s8),
                KButton(
                  label: 'Clear',
                  icon: LucideIcons.eraser,
                  variant: KButtonVariant.tertiary,
                  isCompact: true,
                  onPressed: isOnline && controller.hasSignature
                      ? controller.clear
                      : null,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _SignaturePainter extends CustomPainter {
  const _SignaturePainter({
    required this.strokes,
    required this.strokeColor,
    required this.guideColor,
  });

  final List<List<Offset>> strokes;
  final Color strokeColor;
  final Color guideColor;

  @override
  void paint(Canvas canvas, Size size) {
    final baselineY = size.height * 0.78;
    canvas.drawLine(
      Offset(KSpacing.s16, baselineY),
      Offset(size.width - KSpacing.s16, baselineY),
      Paint()
        ..color = guideColor
        ..strokeWidth = 1,
    );

    final paint = Paint()
      ..color = strokeColor
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      if (stroke.isEmpty) continue;
      if (stroke.length == 1) {
        canvas.drawCircle(
          stroke.first,
          1.5,
          paint..style = PaintingStyle.fill,
        );
        paint.style = PaintingStyle.stroke;
        continue;
      }
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (var i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx, stroke[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) => true;
}
