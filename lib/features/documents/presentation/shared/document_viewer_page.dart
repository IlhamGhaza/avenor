import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../app/shared_routes.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/domain/ui_effect.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/security/security_hardening.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_effect_listener.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_state_view.dart';
import '../../../../design_system/components/k_title_block.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';
import '../../domain/entities/document_models.dart';
import '../../domain/repositories/document_repository.dart';
import 'documents_list_view.dart';

/// Controller for `F-DOC-02` / `A-DOC-02` Document viewer (`M3-05`).
class DocumentViewerController extends GetxController {
  DocumentViewerController(this._documents, this.documentId);

  final DocumentRepository _documents;
  final String documentId;

  final state = Rx<ViewState<DocumentItem>>(const Loading());
  final selectedVersionId = RxnString();
  final pdfBytes = Rxn<Uint8List>();
  final isDownloading = false.obs;
  final isPolling = false.obs;
  final savedFilePath = RxnString();
  final effects = UiEffectBus();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    state.value = const Loading();
    final res = await _documents.getDocument(documentId);
    switch (res) {
      case Err(:final failure):
        state.value = Failure(failure);
      case Ok(:final value):
        state.value = Success(value);
        selectedVersionId.value ??=
            value.latestVersion?.id ?? value.versions.firstOrNull?.id;
        final active = activeVersion;
        if (active != null && active.status.isPending) {
          await _pollActive(active.id);
        } else if (active != null &&
            active.status.isReady &&
            active.downloadUrl != null) {
          await loadPdfPreview(active.downloadUrl!);
        }
    }
  }

  Future<void> _pollActive(String versionId) async {
    isPolling.value = true;
    final polled = await _documents.pollUntilReady(
      documentId,
      versionId: versionId,
    );
    isPolling.value = false;
    if (polled case Ok(:final value)) {
      state.value = Success(value);
      final active = activeVersion;
      if (active != null &&
          active.status.isReady &&
          active.downloadUrl != null) {
        await loadPdfPreview(active.downloadUrl!);
      }
    }
  }

  DocumentItem? get currentDocument => switch (state.value) {
        Success(:final data) => data,
        _ => null,
      };

  DocumentVersion? get activeVersion {
    final doc = currentDocument;
    if (doc == null) return null;
    final id = selectedVersionId.value;
    if (id != null) {
      for (final v in doc.versions) {
        if (v.id == id) return v;
      }
    }
    return doc.latestVersion ?? doc.versions.firstOrNull;
  }

  Future<void> selectVersion(DocumentVersion version) async {
    selectedVersionId.value = version.id;
    pdfBytes.value = null;
    savedFilePath.value = null;
    if (version.status.isReady && version.downloadUrl != null) {
      await loadPdfPreview(version.downloadUrl!);
    }
  }

  Future<void> loadPdfPreview(String url) async {
    isDownloading.value = true;
    final res = await _documents.downloadPdfBytes(url);
    isDownloading.value = false;
    switch (res) {
      case Ok(:final value):
        pdfBytes.value = value;
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  Future<void> savePdfLocally() async {
    final doc = currentDocument;
    final ver = activeVersion;
    final bytes = pdfBytes.value;
    if (doc == null || ver == null) return;
    var data = bytes;
    if (data == null && ver.downloadUrl != null) {
      await loadPdfPreview(ver.downloadUrl!);
      data = pdfBytes.value;
    }
    if (data == null) return;
    try {
      final dir = await getApplicationDocumentsDirectory();
      final safeName = doc.number.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
      final file = File(p.join(dir.path, '${safeName}_v${ver.versionNo}.pdf'));
      await file.writeAsBytes(data, flush: true);
      savedFilePath.value = file.path;
      effects.emit(const ShowMessage(MessageKey.documentDownloaded));
    } catch (_) {
      effects.emit(const ShowMessage(MessageKey.actionFailed));
    }
  }

  @override
  void onClose() {
    effects.dispose();
    super.onClose();
  }
}

/// `F-DOC-02` / `A-DOC-02` PDF viewer, version switcher, download/share & QR info.
class DocumentViewerPage extends GetView<DocumentViewerController> {
  const DocumentViewerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final isId = Localizations.localeOf(context).languageCode == 'id';

    return SecureScreenGuard(
      child: KEffectListener(
      bus: controller.effects,
      messageMapper: (k) => FailureMessages.messageForContext(context, k),
      failureMapper: (f) => FailureMessages.forContext(context, f),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          title: Text(isId ? 'Dokumen' : 'Document'),
        ),
        body: Obx(
          () => RefreshIndicator(
            onRefresh: controller.load,
            child: KStateView<DocumentItem>(
              state: controller.state.value,
              onRetry: controller.load,
              builder: (context, doc) {
                final version = controller.activeVersion;
                final bytes = controller.pdfBytes.value;
                final isPdfHeaderValid = bytes != null &&
                    bytes.length >= 4 &&
                    bytes[0] == 0x25 &&
                    bytes[1] == 0x50 &&
                    bytes[2] == 0x44 &&
                    bytes[3] == 0x46;

                return ListView(
                  padding: const EdgeInsets.all(KSpacing.s16),
                  children: [
                    KTitleBlock(
                      code: doc.number,
                      locationLine: DocumentUiHelpers.docTypeLabel(
                        doc.docType,
                        isId: isId,
                      ),
                      status: version != null
                          ? DocumentUiHelpers.versionStatusChip(
                              version.status,
                              isId: isId,
                            )
                          : null,
                    ),
                    if (version != null && version.status.isSuperseded) ...[
                      const SizedBox(height: KSpacing.s12),
                      Container(
                        padding: const EdgeInsets.all(KSpacing.s12),
                        decoration: BoxDecoration(
                          color: colors.warningTint,
                          borderRadius: KRadii.smAll,
                          border: Border.all(color: colors.warningText),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              LucideIcons.alertTriangle,
                              size: 18,
                              color: colors.warningText,
                            ),
                            const SizedBox(width: KSpacing.s8),
                            Expanded(
                              child: Text(
                                isId
                                    ? 'Versi ini telah digantikan oleh versi yang lebih baru.'
                                    : 'Superseded version — a newer version of this document exists.',
                                style: type.body.copyWith(
                                  color: colors.warningText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (doc.versions.length > 1) ...[
                      const SizedBox(height: KSpacing.s16),
                      Wrap(
                        spacing: KSpacing.s8,
                        runSpacing: KSpacing.s8,
                        children: [
                          for (final v in doc.versions)
                            ChoiceChip(
                              key: ValueKey('ver_${v.id}'),
                              label: Text('v${v.versionNo} (${v.status.wireValue})'),
                              selected: version?.id == v.id,
                              onSelected: (_) => controller.selectVersion(v),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: KSpacing.s16),
                    if (version != null)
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
                            Row(
                              children: [
                                Icon(
                                  LucideIcons.fileCheck2,
                                  color: colors.structural,
                                ),
                                const SizedBox(width: KSpacing.s8),
                                Expanded(
                                  child: Text(
                                    '${doc.number} · v${version.versionNo}',
                                    style: type.h3.copyWith(
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: KSpacing.s12),
                            if (controller.isPolling.value ||
                                version.status.isPending)
                              Row(
                                children: [
                                  const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  const SizedBox(width: KSpacing.s12),
                                  Expanded(
                                    child: Text(
                                      isId
                                          ? 'Server sedang membuat dokumen PDF...'
                                          : 'Generating PDF on server...',
                                      style: type.body.copyWith(
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            else if (version.status.isFailed)
                              Text(
                                version.failureReason ??
                                    (isId
                                        ? 'Pembuatan PDF gagal.'
                                        : 'PDF generation failed.'),
                                style: type.body.copyWith(
                                  color: colors.dangerText,
                                ),
                              )
                            else if (controller.isDownloading.value)
                              Row(
                                children: [
                                  const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  const SizedBox(width: KSpacing.s12),
                                  Text(
                                    isId
                                        ? 'Memuat pratinjau PDF...'
                                        : 'Loading PDF preview...',
                                    style: type.body.copyWith(
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ],
                              )
                            else if (bytes != null) ...[
                              Text(
                                isPdfHeaderValid
                                    ? (isId
                                        ? 'PDF siap (${(bytes.length / 1024).toStringAsFixed(1)} KB)'
                                        : 'PDF ready (${(bytes.length / 1024).toStringAsFixed(1)} KB)')
                                    : '${bytes.length} bytes downloaded',
                                style: type.body.copyWith(
                                  color: colors.textPrimary,
                                ),
                              ),
                              if (version.sha256 != null &&
                                  version.sha256!.isNotEmpty) ...[
                                const SizedBox(height: KSpacing.s4),
                                Text(
                                  'SHA-256: ${version.sha256}',
                                  style: type.caption.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                              if (controller.savedFilePath.value != null) ...[
                                const SizedBox(height: KSpacing.s8),
                                Text(
                                  '${isId ? "Tersimpan di" : "Saved to"}: ${controller.savedFilePath.value}',
                                  style: type.caption.copyWith(
                                    color: colors.successText,
                                  ),
                                ),
                              ],
                            ],
                            const SizedBox(height: KSpacing.s16),
                            Wrap(
                              spacing: KSpacing.s8,
                              runSpacing: KSpacing.s8,
                              children: [
                                KButton(
                                  label: isId ? 'Unduh PDF' : 'Download PDF',
                                  icon: LucideIcons.download,
                                  isCompact: true,
                                  onPressed: version.status.isReady &&
                                          version.downloadUrl != null
                                      ? controller.savePdfLocally
                                      : null,
                                ),
                                KButton(
                                  label: isId ? 'Bagikan tautan' : 'Share link',
                                  icon: LucideIcons.share2,
                                  variant: KButtonVariant.secondary,
                                  isCompact: true,
                                  onPressed: version.status.isReady &&
                                          version.downloadUrl != null
                                      ? () async {
                                          await Clipboard.setData(
                                            ClipboardData(
                                              text: version.downloadUrl!,
                                            ),
                                          );
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  isId
                                                      ? 'Tautan unduhan sementara disalin'
                                                      : 'Short-lived download link copied',
                                                ),
                                              ),
                                            );
                                          }
                                        }
                                      : null,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    if (version != null && version.qrToken.isNotEmpty) ...[
                      const SizedBox(height: KSpacing.s16),
                      KSection(
                        title: isId ? 'Verifikasi QR' : 'QR verification',
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(KSpacing.s16),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(KSpacing.s8),
                                  decoration: BoxDecoration(
                                    color: colors.surface,
                                    borderRadius: KRadii.smAll,
                                    border: Border.all(color: colors.divider),
                                  ),
                                  child: QrImageView(
                                    data: version.verifyUrl,
                                    size: 96,
                                    backgroundColor: colors.surface,
                                  ),
                                ),
                                const SizedBox(width: KSpacing.s16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isId
                                            ? 'Pindai QR pada dokumen untuk memverifikasi keaslian dan status versi.'
                                            : 'Scan the QR code on the PDF to verify authenticity and current version status.',
                                        style: type.caption.copyWith(
                                          color: colors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: KSpacing.s12),
                                      KButton(
                                        label: isId
                                            ? 'Verifikasi sekarang'
                                            : 'Verify now',
                                        icon: LucideIcons.shieldCheck,
                                        variant: KButtonVariant.secondary,
                                        isCompact: true,
                                        onPressed: () => Get.toNamed<void>(
                                          SharedRoutes.verifyDocument
                                              .replaceFirst(
                                            ':qrToken',
                                            version.qrToken,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          KListRow(
                            title: isId ? 'Tautan verifikasi' : 'Verify URL',
                            supporting: version.verifyUrl,
                            trailing: IconButton(
                              tooltip: isId ? 'Salin tautan' : 'Copy link',
                              icon: Icon(
                                LucideIcons.copy,
                                size: 18,
                                color: colors.textSecondary,
                              ),
                              onPressed: () async {
                                await Clipboard.setData(
                                  ClipboardData(text: version.verifyUrl),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
      ),
    );
  }
}
