import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/domain/app_failure.dart';
import '../../../../core/domain/enums.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../core/security/security_hardening.dart';
import '../../../../design_system/components/empty_state.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_state_view.dart';
import '../../../../design_system/components/k_text_field.dart';
import '../../../../design_system/components/k_title_block.dart';
import '../../../../design_system/components/status_chip.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';
import '../../domain/entities/document_models.dart';
import '../../domain/repositories/document_repository.dart';
import 'documents_list_view.dart';

/// Controller for public QR document verification (`M3-06`, `Q-21`).
class DocumentVerifyController extends GetxController {
  DocumentVerifyController(this._documents, {this.initialToken});

  final DocumentRepository _documents;
  final String? initialToken;

  final state = Rx<ViewState<DocumentVerifyResult?>>(const Success(null));
  final lastToken = ''.obs;

  @override
  void onInit() {
    super.onInit();
    final token = initialToken?.trim();
    if (token != null && token.isNotEmpty) {
      verify(token);
    }
  }

  /// Extracts a QR token from either a raw token or a full URL such as
  /// `https://app.avenor.id/l/verify/{qrToken}`.
  static String extractToken(String raw) {
    final trimmed = raw.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri != null && uri.pathSegments.isNotEmpty) {
      final verifyIdx = uri.pathSegments.indexOf('verify');
      if (verifyIdx >= 0 && verifyIdx + 1 < uri.pathSegments.length) {
        return uri.pathSegments[verifyIdx + 1];
      }
    }
    return trimmed;
  }

  Future<void> verify(String rawInput) async {
    final token = extractToken(rawInput);
    if (token.isEmpty) return;
    lastToken.value = token;
    state.value = const Loading();
    final res = await _documents.verifyByQrToken(token);
    switch (res) {
      case Ok(:final value):
        state.value = Success(value);
      case Err(:final failure):
        if (failure is NotFoundFailure) {
          state.value = const Empty();
        } else {
          state.value = Failure(failure);
        }
    }
  }
}

/// Public QR document verification screen (`M3-06`, `Q-21`).
/// Never displays personal data; shows document number, version, current/superseded
/// status, issue date, project/unit code, and SHA-256 fingerprint.
class DocumentVerifyPage extends GetView<DocumentVerifyController> {
  const DocumentVerifyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final isId = Localizations.localeOf(context).languageCode == 'id';
    final tokenCtrl = TextEditingController(text: controller.lastToken.value);

    return SecureScreenGuard(
      child: Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(isId ? 'Verifikasi dokumen' : 'Verify document'),
      ),
      body: Obx(
        () => ListView(
          padding: const EdgeInsets.all(KSpacing.s16),
          children: [
            Container(
              padding: const EdgeInsets.all(KSpacing.s16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: KRadii.mdAll,
                border: Border.all(color: colors.divider),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  KTextField(
                    label: isId
                        ? 'Kode QR atau tautan verifikasi'
                        : 'QR token or verification link',
                    helperText: isId
                        ? 'Tempel tautan dari QR dokumen serah terima atau inspeksi.'
                        : 'Paste the verification URL or token from a handover or inspection PDF.',
                    controller: tokenCtrl,
                  ),
                  const SizedBox(height: KSpacing.s12),
                  KButton(
                    label: isId ? 'Periksa dokumen' : 'Verify document',
                    icon: LucideIcons.shieldCheck,
                    onPressed: () => controller.verify(tokenCtrl.text),
                  ),
                ],
              ),
            ),
            const SizedBox(height: KSpacing.s16),
            KStateView<DocumentVerifyResult?>(
              state: controller.state.value,
              onRetry: () => controller.verify(controller.lastToken.value),
              emptyBuilder: (_) => EmptyState(
                icon: LucideIcons.shieldAlert,
                headline: isId
                    ? 'Dokumen tidak ditemukan'
                    : 'Document not found',
                message: isId
                    ? 'Kode QR tidak cocok dengan dokumen resmi AVENOR mana pun.'
                    : 'This QR token does not match any issued AVENOR document.',
              ),
              builder: (context, result) {
                if (result == null) {
                  return EmptyState(
                    icon: LucideIcons.qrCode,
                    headline: isId
                        ? 'Masukkan kode verifikasi'
                        : 'Enter a verification token',
                    message: isId
                        ? 'Verifikasi status versi dokumen tanpa memerlukan login.'
                        : 'Verify whether a printed or shared AVENOR PDF is the current version.',
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    KTitleBlock(
                      code: result.number,
                      locationLine: DocumentUiHelpers.docTypeLabel(
                        result.docType,
                        isId: isId,
                      ),
                      status: StatusChip(
                        label: result.isCurrent
                            ? (isId ? 'Versi terbaru' : 'Current version')
                            : (isId ? 'Versi digantikan' : 'Superseded'),
                        icon: result.isCurrent
                            ? LucideIcons.shieldCheck
                            : LucideIcons.alertTriangle,
                        tone: result.isCurrent
                            ? KStatusTone.success
                            : KStatusTone.warning,
                      ),
                    ),
                    const SizedBox(height: KSpacing.s16),
                    KSection(
                      title: isId
                          ? 'Detail verifikasi'
                          : 'Verification details',
                      children: [
                        KListRow(
                          title: isId ? 'Nomor dokumen' : 'Document number',
                          supporting: result.number,
                        ),
                        KListRow(
                          title: isId ? 'Versi' : 'Version',
                          supporting: 'v${result.versionNo}',
                        ),
                        KListRow(
                          title: isId ? 'Tanggal terbit (UTC)' : 'Issued (UTC)',
                          supporting: result.issuedAt,
                        ),
                        KListRow(
                          title: isId ? 'Kode proyek' : 'Project code',
                          supporting: result.projectCode,
                        ),
                        if (result.unitCode != null &&
                            result.unitCode!.isNotEmpty)
                          KListRow(
                            title: isId ? 'Kode unit' : 'Unit code',
                            supporting: result.unitCode!,
                          ),
                        KListRow(
                          title: 'SHA-256',
                          supporting: result.sha256,
                        ),
                      ],
                    ),
                    const SizedBox(height: KSpacing.s12),
                    Text(
                      isId
                          ? 'Halaman verifikasi publik ini tidak menampilkan data pribadi.'
                          : 'This public verification view intentionally excludes personal data.',
                      style: type.caption.copyWith(color: colors.textSecondary),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
      ),
    );
  }
}
