import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/domain/result.dart';
import '../../../../core/domain/ui_effect.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_effect_listener.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_state_view.dart';
import '../../../../design_system/components/k_title_block.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';
import '../../domain/repositories/project_repository.dart';

final class UnitQrViewData {
  const UnitQrViewData({
    required this.unitCode,
    required this.qrToken,
    this.imageUrl,
  });

  final String unitCode;
  final String qrToken;
  final String? imageUrl;

  String get qrLink => 'https://app.avenor.id/l/units/qr/$qrToken';
}

/// Controller for Admin Unit QR (`A-QR-01`, `M2-07`, `FR-PROP-07`).
class AdminUnitQrController extends GetxController {
  AdminUnitQrController(this._repo, this.unitId);

  final ProjectRepository _repo;
  final String unitId;

  final state = Rx<ViewState<UnitQrViewData>>(const Loading());
  final effects = UiEffectBus();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    state.value = const Loading();
    final unitRes = await _repo.getUnit(unitId);
    final qrRes = await _repo.getUnitQr(unitId);
    switch (qrRes) {
      case Ok(:final value):
        final code = switch (unitRes) {
          Ok(:final value) => value.code,
          Err() => unitId,
        };
        state.value = Success(
          UnitQrViewData(
            unitCode: code,
            qrToken: value.qrToken,
            imageUrl: value.imageUrl,
          ),
        );
      case Err(:final failure):
        state.value = Failure(failure);
    }
  }

  Future<void> copyQrLink(String link) async {
    await Clipboard.setData(ClipboardData(text: link));
    effects.emit(const ShowMessage(MessageKey.savedOnPhone));
  }

  @override
  void onClose() {
    effects.dispose();
    super.onClose();
  }
}

/// Admin Unit QR page (`A-QR-01`).
class AdminUnitQrPage extends GetView<AdminUnitQrController> {
  const AdminUnitQrPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;

    return KEffectListener(
      bus: controller.effects,
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(title: const Text('Unit QR code')),
        body: Obx(
          () => KStateView<UnitQrViewData>(
            state: controller.state.value,
            onRetry: controller.load,
            builder: (context, data) => ListView(
              padding: const EdgeInsets.all(KSpacing.s16),
              children: [
                KTitleBlock(
                  code: data.unitCode,
                  locationLine:
                      'Scan with AVENOR Field to open this unit directly',
                ),
                const SizedBox(height: KSpacing.s16),
                KSection(
                  title: 'Printable QR',
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(KSpacing.s24),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(KSpacing.s16),
                            decoration: BoxDecoration(
                              color: colors.surface,
                              borderRadius: KRadii.mdAll,
                              border: Border.all(color: colors.divider),
                            ),
                            child: QrImageView(
                              data: data.qrLink,
                              size: 220,
                              eyeStyle: QrEyeStyle(
                                eyeShape: QrEyeShape.square,
                                color: colors.textPrimary,
                              ),
                              dataModuleStyle: QrDataModuleStyle(
                                dataModuleShape: QrDataModuleShape.square,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: KSpacing.s16),
                          Text(
                            data.qrToken,
                            style: type.caption
                                .copyWith(color: colors.textSecondary),
                          ),
                          const SizedBox(height: KSpacing.s16),
                          SizedBox(
                            width: double.infinity,
                            child: KButton(
                              label: 'Copy QR link',
                              icon: LucideIcons.copy,
                              onPressed: () =>
                                  controller.copyQrLink(data.qrLink),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
