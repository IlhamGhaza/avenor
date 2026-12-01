import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../../core/sync/storage_watchdog.dart';
import '../../../../core/sync/sync_coordinator.dart';
import '../../../../core/utils/id_gen.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';
import '../../data/services/location_capture_service.dart';
import '../../domain/entities/evidence_models.dart';

/// Controller for Field Camera with GPS pre-prompt, storage watchdog gate, and
/// Ghost Overlay of before-photo (`F-EVD-01`, `M2-05`, `M2-10`, `M2-14`).
class FieldCameraController extends GetxController {
  FieldCameraController({
    required StorageWatchdog storageWatchdog,
    LocationCaptureService? locationService,
    this.ghostOverlayPath,
    this.ghostOverlayUrl,
  })  : _storageWatchdog = storageWatchdog,
        _locationService = locationService ?? PlatformLocationCaptureService();

  final StorageWatchdog _storageWatchdog;
  final LocationCaptureService _locationService;
  final String? ghostOverlayPath;
  final String? ghostOverlayUrl;

  final captured = <EvidenceDraft>[].obs;
  final gpsEnabled = false.obs;
  final lastGps = Rxn<GpsReading>();
  final ghostEnabled = true.obs;
  final ghostOpacity = 0.35.obs;
  final storageBlocked = false.obs;
  final isCapturing = false.obs;

  bool get hasGhostOverlay =>
      (ghostOverlayPath != null && ghostOverlayPath!.isNotEmpty) ||
      (ghostOverlayUrl != null && ghostOverlayUrl!.isNotEmpty);

  @override
  void onInit() {
    super.onInit();
    _checkStorage();
  }

  Future<void> _checkStorage() async {
    final snap = await _storageWatchdog.inspect();
    storageBlocked.value = !snap.canCapture;
  }

  Future<void> enableGpsAfterPrePrompt() async {
    gpsEnabled.value = true;
    lastGps.value = await _locationService.captureCurrentLocation();
  }

  void disableGps() {
    gpsEnabled.value = false;
    lastGps.value = null;
  }

  /// Captures a frame and appends an [EvidenceDraft] to the review strip.
  Future<void> captureFrame({String? injectedFilePath}) async {
    if (storageBlocked.value || isCapturing.value) return;
    isCapturing.value = true;
    try {
      String path;
      if (injectedFilePath != null) {
        path = injectedFilePath;
      } else {
        final dir = await getTemporaryDirectory();
        final file = File(p.join(dir.path, 'capture_${IdGen.v7()}.jpg'));
        await file.writeAsBytes([0xFF, 0xD8, 0xFF, 0xD9]);
        path = file.path;
      }
      GpsReading? gps;
      if (gpsEnabled.value) {
        gps = await _locationService.captureCurrentLocation() ?? lastGps.value;
        lastGps.value = gps;
      }
      captured.add(
        EvidenceDraft(
          sourcePath: path,
          gps: gps,
          deviceModel: Platform.operatingSystem,
        ),
      );
    } finally {
      isCapturing.value = false;
    }
  }

  void removeAt(int index) {
    if (index >= 0 && index < captured.length) {
      captured.removeAt(index);
    }
  }

  void confirmUsePhotos() {
    Get.back<List<EvidenceDraft>>(result: captured.toList());
  }
}

/// Camera capture screen with ghost before-photo overlay (`F-EVD-01`, `M2-14`).
class FieldCameraPage extends GetView<FieldCameraController> {
  const FieldCameraPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('Capture evidence'),
        actions: [
          Obx(
            () => IconButton(
              tooltip: controller.gpsEnabled.value
                  ? 'Disable GPS tag'
                  : 'Enable GPS tag',
              icon: Icon(
                controller.gpsEnabled.value
                    ? LucideIcons.mapPin
                    : LucideIcons.mapPinOff,
                color: controller.gpsEnabled.value
                    ? colors.selectedIndicator
                    : colors.structural,
              ),
              onPressed: () => _toggleGps(context),
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.storageBlocked.value) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(KSpacing.s24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.hardDrive,
                    size: 40,
                    color: colors.dangerText,
                  ),
                  const SizedBox(height: KSpacing.s16),
                  Text(
                    'Storage is critically low',
                    style: type.h2.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: KSpacing.s8),
                  Text(
                    'Free at least 300 MB before capturing new evidence photos so nothing is lost.',
                    textAlign: TextAlign.center,
                    style: type.body.copyWith(color: colors.textSecondary),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(KSpacing.s16),
                child: Container(
                  decoration: BoxDecoration(
                    color: colors.surfaceSecondary,
                    borderRadius: KRadii.mdAll,
                    border: Border.all(color: colors.divider),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              LucideIcons.camera,
                              size: 48,
                              color: colors.textSecondary,
                            ),
                            const SizedBox(height: KSpacing.s8),
                            Text(
                              'Align frame and tap Capture photo',
                              style: type.body
                                  .copyWith(color: colors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      if (controller.hasGhostOverlay &&
                          controller.ghostEnabled.value)
                        IgnorePointer(
                          child: Opacity(
                            opacity: controller.ghostOpacity.value,
                            child: _GhostOverlayImage(
                              localPath: controller.ghostOverlayPath,
                              url: controller.ghostOverlayUrl,
                            ),
                          ),
                        ),
                      if (controller.gpsEnabled.value)
                        Positioned(
                          top: KSpacing.s12,
                          left: KSpacing.s12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: KSpacing.s8,
                              vertical: KSpacing.s4,
                            ),
                            decoration: BoxDecoration(
                              color: colors.surface,
                              borderRadius: KRadii.xsAll,
                              border: Border.all(color: colors.divider),
                            ),
                            child: Text(
                              controller.lastGps.value != null
                                  ? 'GPS device-reported (±${controller.lastGps.value!.accuracyMeters?.round() ?? 0} m)'
                                  : 'GPS device-reported',
                              style: type.caption
                                  .copyWith(color: colors.textPrimary),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (controller.hasGhostOverlay)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: KSpacing.s16),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.layers,
                      size: 18,
                      color: colors.structural,
                    ),
                    const SizedBox(width: KSpacing.s8),
                    Text(
                      'Before ghost',
                      style: type.label.copyWith(color: colors.textPrimary),
                    ),
                    Switch(
                      value: controller.ghostEnabled.value,
                      onChanged: (v) => controller.ghostEnabled.value = v,
                    ),
                    Expanded(
                      child: Slider(
                        value: controller.ghostOpacity.value,
                        min: 0.0,
                        max: 0.7,
                        onChanged: controller.ghostEnabled.value
                            ? (v) => controller.ghostOpacity.value = v
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            if (controller.captured.isNotEmpty)
              SizedBox(
                height: 76,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: KSpacing.s16),
                  itemCount: controller.captured.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: KSpacing.s8),
                  itemBuilder: (_, index) {
                    return Stack(
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: KRadii.smAll,
                            border: Border.all(color: colors.divider),
                          ),
                          child: Center(
                            child: Text(
                              '#${index + 1}',
                              style: type.label
                                  .copyWith(color: colors.textPrimary),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: InkWell(
                            onTap: () => controller.removeAt(index),
                            child: Icon(
                              LucideIcons.x,
                              size: 16,
                              color: colors.dangerText,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(KSpacing.s16),
                child: Row(
                  children: [
                    Expanded(
                      child: KButton(
                        label: 'Capture photo',
                        icon: LucideIcons.camera,
                        variant: KButtonVariant.secondary,
                        isLoading: controller.isCapturing.value,
                        onPressed: controller.captureFrame,
                      ),
                    ),
                    const SizedBox(width: KSpacing.s12),
                    Expanded(
                      child: KButton(
                        label: controller.captured.isEmpty
                            ? 'Use photos'
                            : 'Use ${controller.captured.length} photo${controller.captured.length == 1 ? '' : 's'}',
                        icon: LucideIcons.check,
                        onPressed: controller.captured.isEmpty
                            ? null
                            : controller.confirmUsePhotos,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Future<void> _toggleGps(BuildContext context) async {
    if (controller.gpsEnabled.value) {
      controller.disableGps();
      return;
    }
    final allowed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Include device-reported location?'),
        content: const Text(
          'AVENOR records optional GPS coordinates and accuracy on evidence photos. Coordinates are labelled as device-reported. You can work without location.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Not now'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Enable GPS tag'),
          ),
        ],
      ),
    );
    if (allowed == true) {
      await controller.enableGpsAfterPrePrompt();
    }
  }
}

class _GhostOverlayImage extends StatelessWidget {
  const _GhostOverlayImage({this.localPath, this.url});
  final String? localPath;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    if (localPath != null && File(localPath!).existsSync()) {
      return Image.file(
        File(localPath!),
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => _fallback(colors),
      );
    }
    if (url != null && url!.isNotEmpty) {
      return Image.network(
        url!,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => _fallback(colors),
      );
    }
    return _fallback(colors);
  }

  Widget _fallback(KColors colors) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: colors.selectedIndicator, width: 2),
      ),
      child: Center(
        child: Text(
          'Before-photo alignment guide',
          style: TextStyle(color: colors.textPrimary),
        ),
      ),
    );
  }
}

/// Helper binding for `FieldRoutes.evidenceCapture`.
class FieldCameraBinding extends Bindings {
  @override
  void dependencies() {
    final args = Get.arguments as Map<String, dynamic>?;
    final coordinator = Get.find<SyncCoordinator>();
    Get.lazyPut(
      () => FieldCameraController(
        storageWatchdog: coordinator.storageWatchdog,
        ghostOverlayPath: args?['ghostOverlayPath'] as String?,
        ghostOverlayUrl: args?['ghostOverlayUrl'] as String?,
      ),
    );
  }
}
