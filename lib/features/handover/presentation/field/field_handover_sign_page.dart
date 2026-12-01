import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/network/connectivity_guard.dart';
import '../../../../core/security/security_hardening.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_signature_pad.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';

/// Controller for `F-HND-03` Online-only signature capture screen (`M3-02`).
class FieldHandoverSignController extends GetxController {
  FieldHandoverSignController({
    required this.signerName,
    required this.documentContext,
    required this.actionLabel,
    OnlineStatusChecker? onlineChecker,
  }) : _onlineChecker = onlineChecker ?? OnlineStatusChecker();

  final String signerName;
  final String documentContext;
  final String actionLabel;
  final OnlineStatusChecker _onlineChecker;

  final signatureController = KSignatureController();
  final isOnline = true.obs;
  final isExporting = false.obs;
  final hasStrokes = false.obs;

  @override
  void onInit() {
    super.onInit();
    signatureController.addListener(_syncStrokeState);
    refreshConnectivity();
  }

  void _syncStrokeState() {
    hasStrokes.value = signatureController.hasSignature;
  }

  Future<void> refreshConnectivity() async {
    isOnline.value = await _onlineChecker.isOnline();
  }

  Future<String?> exportSignatureBase64() async {
    isOnline.value = await _onlineChecker.isOnline();
    if (!isOnline.value || !signatureController.hasSignature) return null;
    isExporting.value = true;
    try {
      return await signatureController.exportPngBase64();
    } finally {
      isExporting.value = false;
    }
  }

  @override
  void onClose() {
    signatureController.removeListener(_syncStrokeState);
    signatureController.dispose();
    super.onClose();
  }
}

/// `F-HND-03` Online-only signature screen (`US-HND-02`, `A-09`, `A-20`).
/// Returns the exported base64 PNG via `Get.back(result: base64)`.
class FieldHandoverSignPage extends GetView<FieldHandoverSignController> {
  const FieldHandoverSignPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final isId = Localizations.localeOf(context).languageCode == 'id';

    return SecureScreenGuard(
      child: Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(isId ? 'Tanda tangan' : 'Signature'),
      ),
      body: SafeArea(
        child: Obx(
          () => ListView(
            padding: const EdgeInsets.all(KSpacing.s16),
            children: [
              KSignaturePad(
                controller: controller.signatureController,
                signerName: controller.signerName,
                documentContext: controller.documentContext,
                isOnline: controller.isOnline.value,
                label: isId ? 'Tanda tangan' : 'Signature',
                offlineMessage: isId
                    ? 'Hubungkan ke internet untuk menandatangani'
                    : 'Connect to the internet to sign',
              ),
              const SizedBox(height: KSpacing.s16),
              Text(
                isId
                    ? 'Tanda tangan Anda akan mencatat identitas penandatangan, waktu server, dan hash versi dokumen yang ditampilkan.'
                    : 'Your signature records your identity, server timestamp, and the hash of the document version shown.',
                style: type.caption.copyWith(color: colors.textSecondary),
              ),
              const SizedBox(height: KSpacing.s24),
              KButton(
                label: controller.actionLabel,
                icon: LucideIcons.check,
                isLoading: controller.isExporting.value,
                onPressed: controller.isOnline.value &&
                        controller.hasStrokes.value &&
                        !controller.isExporting.value
                    ? () async {
                        final b64 = await controller.exportSignatureBase64();
                        if (b64 != null && b64.isNotEmpty) {
                          Get.back<String>(result: b64);
                        }
                      }
                    : null,
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
