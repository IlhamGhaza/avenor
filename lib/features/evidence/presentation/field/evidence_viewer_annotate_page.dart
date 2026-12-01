import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/domain/result.dart';
import '../../../../core/domain/ui_effect.dart';
import '../../../../design_system/components/empty_state.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_effect_listener.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';
import '../../domain/entities/evidence_models.dart';
import '../../domain/repositories/evidence_repository.dart';

/// Controller for Evidence Viewer & Vector Annotation Editor (`F-EVD-02`, `M2-06`).
class EvidenceViewerController extends GetxController {
  EvidenceViewerController(this._repo, this.evidenceId);

  final EvidenceRepository _repo;
  final String evidenceId;

  final item = Rxn<EvidenceItem>();
  final isLoading = true.obs;
  final isAnnotating = false.obs;
  final isSaving = false.obs;
  final activeTool = 'arrow'.obs; // arrow | circle | rectangle | freehand | text
  final activeColor = 'danger'.obs; // danger | warning | info | structural

  final shapes = <AnnotationShape>[].obs;
  final _undoStack = <List<AnnotationShape>>[];
  final _redoStack = <List<AnnotationShape>>[];
  final effects = UiEffectBus();

  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    final res = await _repo.getEvidence(evidenceId);
    if (res case Ok(:final value)) {
      item.value = value;
      shapes.assignAll(value.annotations);
    }
    isLoading.value = false;
  }

  void addShape(AnnotationShape shape) {
    _undoStack.add(List<AnnotationShape>.of(shapes));
    _redoStack.clear();
    shapes.add(shape);
  }

  void undo() {
    if (_undoStack.isEmpty) return;
    _redoStack.add(List<AnnotationShape>.of(shapes));
    shapes.assignAll(_undoStack.removeLast());
  }

  void redo() {
    if (_redoStack.isEmpty) return;
    _undoStack.add(List<AnnotationShape>.of(shapes));
    shapes.assignAll(_redoStack.removeLast());
  }

  void clearShapes() {
    if (shapes.isEmpty) return;
    _undoStack.add(List<AnnotationShape>.of(shapes));
    _redoStack.clear();
    shapes.clear();
  }

  Future<void> saveAnnotations() async {
    final current = item.value;
    if (current == null) return;
    isSaving.value = true;
    final res = await _repo.saveAnnotations(
      evidenceId: current.id,
      shapes: shapes.toList(),
      expectedVersion: current.annotationsVersion,
    );
    isSaving.value = false;
    switch (res) {
      case Ok():
        isAnnotating.value = false;
        effects.emit(const ShowMessage(MessageKey.savedOnPhone));
        await load();
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  @override
  void onClose() {
    effects.dispose();
    super.onClose();
  }
}

/// Evidence Viewer & Vector Annotation Editor (`F-EVD-02`, `FR-EVD-07`).
/// Originals are never modified; annotations render as a normalized vector overlay.
class EvidenceViewerAnnotatePage extends GetView<EvidenceViewerController> {
  const EvidenceViewerAnnotatePage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;

    return KEffectListener(
      bus: controller.effects,
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          title: const Text('Evidence'),
          actions: [
            Obx(
              () => IconButton(
                tooltip: controller.isAnnotating.value
                    ? 'Stop annotating'
                    : 'Annotate photo',
                icon: Icon(
                  controller.isAnnotating.value
                      ? LucideIcons.x
                      : LucideIcons.pencil,
                ),
                onPressed: () =>
                    controller.isAnnotating.value = !controller.isAnnotating.value,
              ),
            ),
          ],
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }
          final ev = controller.item.value;
          if (ev == null) {
            return const EmptyState(
              icon: LucideIcons.imageOff,
              headline: 'Evidence not found',
              message: 'This photo is not available on this device.',
            );
          }

          final annotating = controller.isAnnotating.value;
          return Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(KSpacing.s16),
                  child: _AnnotationCanvas(
                    evidence: ev,
                    shapes: controller.shapes.toList(),
                    isAnnotating: annotating,
                    activeTool: controller.activeTool.value,
                    activeColorKey: controller.activeColor.value,
                    onShapeCreated: controller.addShape,
                  ),
                ),
              ),
              if (annotating)
                _AnnotationToolbar(controller: controller)
              else
                _EvidenceMetadataPanel(ev: ev, colors: colors, type: type),
            ],
          );
        }),
      ),
    );
  }
}

class _AnnotationCanvas extends StatefulWidget {
  const _AnnotationCanvas({
    required this.evidence,
    required this.shapes,
    required this.isAnnotating,
    required this.activeTool,
    required this.activeColorKey,
    required this.onShapeCreated,
  });

  final EvidenceItem evidence;
  final List<AnnotationShape> shapes;
  final bool isAnnotating;
  final String activeTool;
  final String activeColorKey;
  final ValueChanged<AnnotationShape> onShapeCreated;

  @override
  State<_AnnotationCanvas> createState() => _AnnotationCanvasState();
}

class _AnnotationCanvasState extends State<_AnnotationCanvas> {
  Offset? _dragStart;
  Offset? _dragCurrent;
  List<Offset> _freehandPoints = [];

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final canvas = Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: KRadii.mdAll,
            border: Border.all(color: colors.divider),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _EvidenceBackdrop(evidence: widget.evidence),
              RepaintBoundary(
                child: CustomPaint(
                  painter: AnnotationOverlayPainter(
                    shapes: [
                      ...widget.shapes,
                      if (_buildDraftShape(size) case final draft?) draft,
                    ],
                    colors: colors,
                  ),
                ),
              ),
              if (widget.evidence.isVoided)
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: KSpacing.s16,
                      vertical: KSpacing.s8,
                    ),
                    decoration: BoxDecoration(
                      color: colors.dangerTint,
                      borderRadius: KRadii.xsAll,
                      border: Border.all(color: colors.dangerText),
                    ),
                    child: Text(
                      'Voided: ${widget.evidence.voidReason ?? ''}',
                      style: context.kType.label
                          .copyWith(color: colors.dangerText),
                    ),
                  ),
                ),
            ],
          ),
        );

        if (!widget.isAnnotating) {
          return InteractiveViewer(minScale: 1, maxScale: 4, child: canvas);
        }

        return GestureDetector(
          onTapUp: widget.activeTool == 'text'
              ? (details) => _promptText(context, details.localPosition, size)
              : null,
          onPanStart: widget.activeTool == 'text'
              ? null
              : (details) {
                  setState(() {
                    _dragStart = details.localPosition;
                    _dragCurrent = details.localPosition;
                    _freehandPoints = [details.localPosition];
                  });
                },
          onPanUpdate: widget.activeTool == 'text'
              ? null
              : (details) {
                  setState(() {
                    _dragCurrent = details.localPosition;
                    if (widget.activeTool == 'freehand') {
                      _freehandPoints.add(details.localPosition);
                    }
                  });
                },
          onPanEnd: widget.activeTool == 'text'
              ? null
              : (_) {
                  final draft = _buildDraftShape(size);
                  setState(() {
                    _dragStart = null;
                    _dragCurrent = null;
                    _freehandPoints = [];
                  });
                  if (draft != null) {
                    widget.onShapeCreated(draft);
                  }
                },
          child: canvas,
        );
      },
    );
  }

  AnnotationShape? _buildDraftShape(Size size) {
    if (_dragStart == null || _dragCurrent == null) return null;
    if (size.width <= 0 || size.height <= 0) return null;
    List<double> norm(Offset o) => [
          (o.dx / size.width).clamp(0.0, 1.0),
          (o.dy / size.height).clamp(0.0, 1.0),
        ];

    if (widget.activeTool == 'freehand') {
      if (_freehandPoints.length < 2) return null;
      return AnnotationShape(
        type: 'freehand',
        colorKey: widget.activeColorKey,
        points: [for (final p in _freehandPoints) norm(p)],
      );
    }
    return AnnotationShape(
      type: widget.activeTool,
      colorKey: widget.activeColorKey,
      from: norm(_dragStart!),
      to: norm(_dragCurrent!),
    );
  }

  Future<void> _promptText(
    BuildContext context,
    Offset localPos,
    Size size,
  ) async {
    final textCtrl = TextEditingController();
    final label = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add annotation label'),
        content: TextField(
          controller: textCtrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'e.g. 30 cm hairline crack'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(textCtrl.text.trim()),
            child: const Text('Add label'),
          ),
        ],
      ),
    );
    textCtrl.dispose();
    if (label == null || label.isEmpty) return;
    widget.onShapeCreated(
      AnnotationShape(
        type: 'text',
        colorKey: widget.activeColorKey,
        at: [
          (localPos.dx / size.width).clamp(0.0, 1.0),
          (localPos.dy / size.height).clamp(0.0, 1.0),
        ],
        text: label,
      ),
    );
  }
}

class _EvidenceBackdrop extends StatelessWidget {
  const _EvidenceBackdrop({required this.evidence});
  final EvidenceItem evidence;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final path = evidence.localPath;
    if (path != null && File(path).existsSync()) {
      return Image.file(
        File(path),
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => _placeholder(colors),
      );
    }
    if (evidence.displayUrl != null && evidence.displayUrl!.isNotEmpty) {
      return Image.network(
        evidence.displayUrl!,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => _placeholder(colors),
      );
    }
    return _placeholder(colors);
  }

  Widget _placeholder(KColors colors) {
    return Center(
      child: Icon(LucideIcons.image, size: 48, color: colors.textSecondary),
    );
  }
}

/// Renders normalized vector annotations on top of evidence (`FR-EVD-07`).
class AnnotationOverlayPainter extends CustomPainter {
  const AnnotationOverlayPainter({
    required this.shapes,
    required this.colors,
  });

  final List<AnnotationShape> shapes;
  final KColors colors;

  Color _resolveColor(String key) => switch (key) {
        'warning' => colors.warning,
        'info' => colors.info,
        'structural' => colors.structural,
        _ => colors.danger,
      };

  @override
  void paint(Canvas canvas, Size size) {
    for (final shape in shapes) {
      final strokeWidth = math.max(2.0, shape.stroke * size.shortestSide);
      final paint = Paint()
        ..color = _resolveColor(shape.colorKey)
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      Offset toPx(List<double> pt) => Offset(pt[0] * size.width, pt[1] * size.height);

      switch (shape.type) {
        case 'arrow':
          if (shape.from != null && shape.to != null) {
            final p1 = toPx(shape.from!);
            final p2 = toPx(shape.to!);
            canvas.drawLine(p1, p2, paint);
            final angle = math.atan2(p2.dy - p1.dy, p2.dx - p1.dx);
            const headLen = 14.0;
            final h1 = Offset(
              p2.dx - headLen * math.cos(angle - math.pi / 6),
              p2.dy - headLen * math.sin(angle - math.pi / 6),
            );
            final h2 = Offset(
              p2.dx - headLen * math.cos(angle + math.pi / 6),
              p2.dy - headLen * math.sin(angle + math.pi / 6),
            );
            canvas.drawLine(p2, h1, paint);
            canvas.drawLine(p2, h2, paint);
          }
        case 'circle':
          if (shape.from != null && shape.to != null) {
            final rect = Rect.fromPoints(toPx(shape.from!), toPx(shape.to!));
            canvas.drawOval(rect, paint);
          }
        case 'rectangle':
          if (shape.from != null && shape.to != null) {
            final rect = Rect.fromPoints(toPx(shape.from!), toPx(shape.to!));
            canvas.drawRect(rect, paint);
          }
        case 'freehand':
          if (shape.points.length >= 2) {
            final path = Path();
            final first = toPx(shape.points.first);
            path.moveTo(first.dx, first.dy);
            for (var i = 1; i < shape.points.length; i++) {
              final pt = toPx(shape.points[i]);
              path.lineTo(pt.dx, pt.dy);
            }
            canvas.drawPath(path, paint);
          }
        case 'text':
          if (shape.at != null && shape.text != null && shape.text!.isNotEmpty) {
            final tp = TextPainter(
              text: TextSpan(
                text: shape.text,
                style: TextStyle(
                  color: _resolveColor(shape.colorKey),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              textDirection: TextDirection.ltr,
            )..layout();
            tp.paint(canvas, toPx(shape.at!));
          }
      }
    }
  }

  @override
  bool shouldRepaint(covariant AnnotationOverlayPainter oldDelegate) =>
      oldDelegate.shapes != shapes;
}

class _AnnotationToolbar extends StatelessWidget {
  const _AnnotationToolbar({required this.controller});
  final EvidenceViewerController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    const tools = [
      ('arrow', LucideIcons.arrowUpRight, 'Arrow'),
      ('circle', LucideIcons.circle, 'Circle'),
      ('rectangle', LucideIcons.square, 'Rectangle'),
      ('freehand', LucideIcons.penTool, 'Freehand'),
      ('text', LucideIcons.type, 'Text'),
    ];

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.all(KSpacing.s16),
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: colors.divider)),
        ),
        child: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final (id, icon, label) in tools) ...[
                      ChoiceChip(
                        avatar: Icon(icon, size: 16),
                        label: Text(label),
                        selected: controller.activeTool.value == id,
                        onSelected: (_) => controller.activeTool.value = id,
                      ),
                      const SizedBox(width: KSpacing.s8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: KSpacing.s12),
              Row(
                children: [
                  IconButton(
                    tooltip: 'Undo',
                    icon: const Icon(LucideIcons.undo2),
                    onPressed: controller.canUndo ? controller.undo : null,
                  ),
                  IconButton(
                    tooltip: 'Redo',
                    icon: const Icon(LucideIcons.redo2),
                    onPressed: controller.canRedo ? controller.redo : null,
                  ),
                  IconButton(
                    tooltip: 'Clear annotations',
                    icon: const Icon(LucideIcons.trash2),
                    onPressed:
                        controller.shapes.isNotEmpty ? controller.clearShapes : null,
                  ),
                  const Spacer(),
                  KButton(
                    label: 'Save annotations',
                    icon: LucideIcons.check,
                    isCompact: true,
                    isLoading: controller.isSaving.value,
                    onPressed: controller.saveAnnotations,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EvidenceMetadataPanel extends StatelessWidget {
  const _EvidenceMetadataPanel({
    required this.ev,
    required this.colors,
    required this.type,
  });

  final EvidenceItem ev;
  final KColors colors;
  final KTypography type;

  @override
  Widget build(BuildContext context) {
    final gpsText = ev.hasGps
        ? '${ev.gpsLat!.toStringAsFixed(5)}, ${ev.gpsLng!.toStringAsFixed(5)}'
            '${ev.gpsAccuracyMeters != null ? ' (±${ev.gpsAccuracyMeters!.round()} m)' : ''} (device-reported)'
        : 'Not recorded';

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          KSpacing.s16,
          0,
          KSpacing.s16,
          KSpacing.s16,
        ),
        child: KSection(
          title: 'Metadata',
          children: [
            Padding(
              padding: const EdgeInsets.all(KSpacing.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kind: ${ev.kind} · Annotations: ${ev.annotations.length}',
                    style: type.label.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: KSpacing.s4),
                  Text(
                    'Captured: ${ev.deviceCapturedAt ?? '—'} (device-reported)',
                    style: type.caption.copyWith(color: colors.textSecondary),
                  ),
                  if (ev.serverReceivedAt != null)
                    Text(
                      'Received: ${ev.serverReceivedAt} (server)',
                      style: type.caption.copyWith(color: colors.textSecondary),
                    ),
                  Text(
                    'GPS: $gpsText',
                    style: type.caption.copyWith(color: colors.textSecondary),
                  ),
                  if (ev.sha256 != null && ev.sha256!.length >= 12)
                    Text(
                      'SHA-256: ${ev.sha256!.substring(0, 12)}…',
                      style: type.caption.copyWith(color: colors.textSecondary),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
