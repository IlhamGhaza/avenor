import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/field/field_routes.dart';
import '../../../../core/domain/result.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';
import '../../domain/entities/floor_plan_models.dart';
import '../../domain/repositories/floor_plan_repository.dart';

/// Controller for Field Floor Plan viewer & pin placement (`F-LOC-01`, `M2-09`).
class FieldFloorPlanController extends GetxController {
  FieldFloorPlanController(
    this._repo, {
    required this.planId,
    this.plan,
    this.placePinMode = false,
  });

  final FloorPlanRepository _repo;
  final String planId;
  final FloorPlanItem? plan;
  final bool placePinMode;

  final markers = <DefectMarker>[].obs;
  final placedPin = Rxn<Offset>();
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    final res = await _repo.listMarkers(planId);
    if (res case Ok(:final value)) {
      markers.assignAll(value);
    }
    isLoading.value = false;
  }

  void setNormalizedPin(double x, double y) {
    placedPin.value = Offset(x.clamp(0.0, 1.0), y.clamp(0.0, 1.0));
  }

  void confirmPlacedPin() {
    final pin = placedPin.value;
    if (pin == null) return;
    Get.back<Map<String, dynamic>>(
      result: {
        'floor_plan_id': planId,
        'x': pin.dx,
        'y': pin.dy,
      },
    );
  }
}

/// Interactive pan/zoom floor plan with severity-shaped defect pins (`F-LOC-01`).
class FieldFloorPlanPage extends GetView<FieldFloorPlanController> {
  const FieldFloorPlanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(
          controller.placePinMode ? 'Drop defect pin' : (controller.plan?.name ?? 'Floor plan'),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return Column(
          children: [
            if (controller.placePinMode)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  KSpacing.s16,
                  KSpacing.s12,
                  KSpacing.s16,
                  0,
                ),
                child: Text(
                  'Tap anywhere on the floor plan to place the defect pin.',
                  style: type.body.copyWith(color: colors.textSecondary),
                ),
              ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(KSpacing.s16),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final size = Size(constraints.maxWidth, constraints.maxHeight);
                    return InteractiveViewer(
                      minScale: 1,
                      maxScale: 4,
                      child: GestureDetector(
                        onTapUp: controller.placePinMode
                            ? (details) {
                                final nx = details.localPosition.dx / size.width;
                                final ny = details.localPosition.dy / size.height;
                                controller.setNormalizedPin(nx, ny);
                              }
                            : null,
                        child: Container(
                          width: size.width,
                          height: size.height,
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: KRadii.mdAll,
                            border: Border.all(color: colors.divider),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              _FloorPlanBackdrop(plan: controller.plan),
                              for (final marker in controller.markers)
                                Positioned(
                                  left: (marker.x * size.width) - 18,
                                  top: (marker.y * size.height) - 18,
                                  child: _SeverityPin(
                                    marker: marker,
                                    onTap: () => Get.toNamed<void>(
                                      FieldRoutes.defectDetail
                                          .replaceFirst(':id', marker.defectId),
                                    ),
                                  ),
                                ),
                              if (controller.placedPin.value case final pin?)
                                Positioned(
                                  left: (pin.dx * size.width) - 18,
                                  top: (pin.dy * size.height) - 18,
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: colors.primaryAction,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: colors.surface,
                                        width: 2,
                                      ),
                                    ),
                                    child: Icon(
                                      LucideIcons.mapPin,
                                      size: 18,
                                      color: colors.onPrimaryAction,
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
            ),
            if (controller.placePinMode)
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(KSpacing.s16),
                  child: SizedBox(
                    width: double.infinity,
                    child: KButton(
                      label: 'Confirm pin location',
                      icon: LucideIcons.mapPin,
                      onPressed: controller.placedPin.value == null
                          ? null
                          : controller.confirmPlacedPin,
                    ),
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }
}

class _FloorPlanBackdrop extends StatelessWidget {
  const _FloorPlanBackdrop({this.plan});
  final FloorPlanItem? plan;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    if (plan?.localPath != null && File(plan!.localPath!).existsSync()) {
      return Image.file(
        File(plan!.localPath!),
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => _gridFallback(colors),
      );
    }
    if (plan?.displayUrl != null && plan!.displayUrl!.isNotEmpty) {
      return Image.network(
        plan!.displayUrl!,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => _gridFallback(colors),
      );
    }
    return _gridFallback(colors);
  }

  Widget _gridFallback(KColors colors) {
    return CustomPaint(
      painter: _BlueprintGridPainter(divider: colors.divider),
      child: Center(
        child: Icon(LucideIcons.map, size: 36, color: colors.textSecondary),
      ),
    );
  }
}

class _BlueprintGridPainter extends CustomPainter {
  const _BlueprintGridPainter({required this.divider});
  final Color divider;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = divider
      ..strokeWidth = 0.75;
    const step = 32.0;
    for (double x = step; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = step; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BlueprintGridPainter oldDelegate) => false;
}

class _SeverityPin extends StatelessWidget {
  const _SeverityPin({required this.marker, required this.onTap});
  final DefectMarker marker;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final (icon, color) = switch (marker.severity) {
      'critical' => (LucideIcons.octagonAlert, colors.dangerText),
      'major' => (LucideIcons.triangleAlert, colors.warningText),
      'minor' => (LucideIcons.circleAlert, colors.warning),
      _ => (LucideIcons.diamond, colors.textSecondary),
    };

    return Semantics(
      button: true,
      label:
          '${marker.severity} defect ${marker.defectCode ?? marker.defectTitle ?? marker.defectId}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: colors.surface,
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
      ),
    );
  }
}
