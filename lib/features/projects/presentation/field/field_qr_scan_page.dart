import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/field/field_routes.dart';
import '../../../../core/domain/app_failure.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/domain/ui_effect.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_effect_listener.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_text_field.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';
import '../../domain/repositories/project_repository.dart';

/// Controller for Field Unit QR Scanner (`F-QR-01`, `M2-07`, `FR-PROP-07`).
class FieldQrScanController extends GetxController {
  FieldQrScanController(this._repo);

  final ProjectRepository _repo;

  final torchOn = false.obs;
  final isResolving = false.obs;
  final errorMessage = RxnString();
  final effects = UiEffectBus();

  /// Extracts a QR token from either a raw token or an AVENOR deep link URL.
  static String extractToken(String raw) {
    final trimmed = raw.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri != null && uri.pathSegments.isNotEmpty) {
      final idx = uri.pathSegments.indexOf('qr');
      if (idx >= 0 && idx + 1 < uri.pathSegments.length) {
        return uri.pathSegments[idx + 1];
      }
    }
    return trimmed;
  }

  Future<void> resolveQr(String rawInput) async {
    final token = extractToken(rawInput);
    if (token.isEmpty) {
      errorMessage.value = 'Enter or scan a unit QR code.';
      return;
    }
    isResolving.value = true;
    errorMessage.value = null;
    final res = await _repo.getUnitByQr(token);
    isResolving.value = false;

    switch (res) {
      case Ok(:final value):
        effects.emit(
          NavigateTo(
            FieldRoutes.unitDetail.replaceFirst(':unitId', value.id),
          ),
        );
      case Err(:final failure):
        errorMessage.value = switch (failure) {
          ForbiddenFailure() =>
            'This unit belongs to a project outside your access.',
          NotFoundFailure() =>
            'No unit matches this QR code. Check the code and try again.',
          _ => 'Could not resolve unit QR. Check connection and try again.',
        };
    }
  }

  @override
  void onClose() {
    effects.dispose();
    super.onClose();
  }
}

/// Field Unit QR Scanner screen (`F-QR-01`).
class FieldQrScanPage extends GetView<FieldQrScanController> {
  const FieldQrScanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final manualCtrl = TextEditingController();

    return KEffectListener(
      bus: controller.effects,
      onNavigate: (route, args) => Get.offNamed<void>(route, arguments: args),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          title: const Text('Scan unit QR'),
          actions: [
            Obx(
              () => IconButton(
                tooltip: controller.torchOn.value ? 'Turn off torch' : 'Turn on torch',
                icon: Icon(
                  controller.torchOn.value
                      ? LucideIcons.flashlightOff
                      : LucideIcons.flashlight,
                ),
                onPressed: () =>
                    controller.torchOn.value = !controller.torchOn.value,
              ),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(KSpacing.s16),
          children: [
            Container(
              height: 220,
              decoration: BoxDecoration(
                color: colors.surfaceSecondary,
                borderRadius: KRadii.mdAll,
                border: Border.all(color: colors.divider),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      LucideIcons.scanLine,
                      size: 48,
                      color: colors.selectedIndicator,
                    ),
                    const SizedBox(height: KSpacing.s8),
                    Text(
                      'Point camera at the unit QR label',
                      style: type.body.copyWith(color: colors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: KSpacing.s16),
            KSection(
              title: 'Manual code entry',
              children: [
                Padding(
                  padding: const EdgeInsets.all(KSpacing.s16),
                  child: Obx(
                    () => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        KTextField(
                          controller: manualCtrl,
                          label: 'Unit QR code or link',
                          hint: 'e.g. qr-unit-a1203',
                          errorText: controller.errorMessage.value,
                        ),
                        const SizedBox(height: KSpacing.s12),
                        KButton(
                          label: 'Open unit',
                          icon: LucideIcons.arrowRight,
                          isLoading: controller.isResolving.value,
                          onPressed: () =>
                              controller.resolveQr(manualCtrl.text),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
