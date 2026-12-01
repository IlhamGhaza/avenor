import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/domain/enums.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/domain/ui_effect.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/security/permission_service.dart';
import '../../../../core/security/session_service.dart';
import '../../../../design_system/components/empty_state.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_effect_listener.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_state_view.dart';
import '../../../../design_system/components/status_chip.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../domain/entities/document_models.dart';
import '../../domain/repositories/document_repository.dart';

/// Shared labels and status chips for document screens.
abstract final class DocumentUiHelpers {
  static String docTypeLabel(String docType, {bool isId = false}) {
    return switch (docType) {
      DocumentType.handoverReport =>
        isId ? 'Berita acara serah terima' : 'Handover report',
      DocumentType.inspectionReport =>
        isId ? 'Laporan inspeksi' : 'Inspection report',
      DocumentType.defectReport => isId ? 'Laporan temuan' : 'Defect report',
      DocumentType.repairReport => isId ? 'Laporan perbaikan' : 'Repair report',
      _ => docType.replaceAll('_', ' '),
    };
  }

  static StatusChip versionStatusChip(
    DocumentVersionStatus status, {
    bool isId = false,
  }) {
    final (label, icon, tone) = switch (status) {
      DocumentVersionStatus.ready => (
          isId ? 'Tersedia' : 'Ready',
          LucideIcons.checkCircle2,
          KStatusTone.success,
        ),
      DocumentVersionStatus.pending => (
          isId ? 'Membuat PDF...' : 'Generating...',
          LucideIcons.loader,
          KStatusTone.info,
        ),
      DocumentVersionStatus.superseded => (
          isId ? 'Digantikan' : 'Superseded',
          LucideIcons.history,
          KStatusTone.warning,
        ),
      DocumentVersionStatus.failed => (
          isId ? 'Gagal' : 'Failed',
          LucideIcons.xCircle,
          KStatusTone.danger,
        ),
      DocumentVersionStatus.unknown => (
          isId ? 'Tidak dikenal' : 'Unknown',
          LucideIcons.helpCircle,
          KStatusTone.neutral,
        ),
    };
    return StatusChip(label: label, icon: icon, tone: tone);
  }
}

/// Controller for `F-DOC-01` / `A-DOC-01` Documents list (`M3-05`).
class DocumentsListController extends GetxController {
  DocumentsListController(
    this._documents,
    this._session,
    this._permissions, {
    this.resourceType,
    this.resourceId,
  });

  final DocumentRepository _documents;
  final SessionService _session;
  final PermissionService _permissions;
  final String? resourceType;
  final String? resourceId;

  final state = Rx<ViewState<List<DocumentItem>>>(const Loading());
  final isGenerating = false.obs;
  final effects = UiEffectBus();

  String? get _activeProjectId =>
      _session.activeOrganization?.projects.firstOrNull?.projectId;

  bool get canGenerate =>
      _permissions.can('document.generate', _activeProjectId);

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    state.value = const Loading();
    final res = await _documents.listDocuments(
      resourceType: resourceType,
      resourceId: resourceId,
      projectId: resourceId == null ? _activeProjectId : null,
    );
    state.value = switch (res) {
      Ok(:final value) => value.isEmpty ? const Empty() : Success(value),
      Err(:final failure) => Failure(failure),
    };
  }

  Future<void> requestGenerate({
    required String docType,
    required String targetResourceType,
    required String targetResourceId,
  }) async {
    isGenerating.value = true;
    final genRes = await _documents.generateDocument(
      docType: docType,
      resourceType: targetResourceType,
      resourceId: targetResourceId,
    );
    switch (genRes) {
      case Err(:final failure):
        isGenerating.value = false;
        effects.emit(ShowFailure(failure));
      case Ok(:final value):
        final pollRes = await _documents.pollUntilReady(
          value.documentId,
          versionId: value.versionId,
        );
        isGenerating.value = false;
        switch (pollRes) {
          case Ok():
            effects.emit(const ShowMessage(MessageKey.documentReady));
            await load();
          case Err(:final failure):
            effects.emit(ShowFailure(failure));
        }
    }
  }

  @override
  void onClose() {
    effects.dispose();
    super.onClose();
  }
}

/// Embeddable documents list view (`F-DOC-01` / `A-DOC-01`).
class DocumentsListView extends GetView<DocumentsListController> {
  const DocumentsListView({
    super.key,
    required this.viewerRoutePattern,
    this.verifyRoute,
  });

  final String viewerRoutePattern;
  final String? verifyRoute;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final isId = Localizations.localeOf(context).languageCode == 'id';

    return KEffectListener(
      bus: controller.effects,
      messageMapper: (k) => FailureMessages.messageForContext(context, k),
      failureMapper: (f) => FailureMessages.forContext(context, f),
      child: Obx(
        () => RefreshIndicator(
          onRefresh: controller.load,
          child: KStateView<List<DocumentItem>>(
            state: controller.state.value,
            onRetry: controller.load,
            emptyBuilder: (_) => EmptyState(
              icon: LucideIcons.fileText,
              headline: isId ? 'Belum ada dokumen' : 'No documents yet',
              message: isId
                  ? 'Laporan inspeksi dan berita acara serah terima akan muncul di sini.'
                  : 'Handover and inspection PDFs will appear here once generated.',
              actionLabel: verifyRoute != null
                  ? (isId ? 'Verifikasi dokumen' : 'Verify document')
                  : null,
              onAction: verifyRoute != null
                  ? () => Get.toNamed<void>(verifyRoute!)
                  : null,
            ),
            builder: (context, items) => ListView(
              padding: const EdgeInsets.all(KSpacing.s16),
              children: [
                KSection(
                  title: isId
                      ? 'Dokumen (${items.length})'
                      : 'Documents (${items.length})',
                  trailing: verifyRoute != null
                      ? KButton(
                          label: isId ? 'Verifikasi QR' : 'Verify QR',
                          variant: KButtonVariant.tertiary,
                          isCompact: true,
                          onPressed: () => Get.toNamed<void>(verifyRoute!),
                        )
                      : null,
                  children: [
                    for (final doc in items)
                      KListRow(
                        key: ValueKey('doc_list_${doc.id}'),
                        title: doc.number,
                        supporting: [
                          DocumentUiHelpers.docTypeLabel(
                            doc.docType,
                            isId: isId,
                          ),
                          if (doc.latestVersion != null)
                            'v${doc.latestVersion!.versionNo}',
                          if (doc.latestVersion?.generatedAt != null)
                            doc.latestVersion!.generatedAt!,
                        ].join(' · '),
                        leading: Icon(
                          LucideIcons.fileText,
                          color: colors.structural,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (doc.latestVersion != null)
                              DocumentUiHelpers.versionStatusChip(
                                doc.latestVersion!.status,
                                isId: isId,
                              ),
                            const SizedBox(width: KSpacing.s4),
                            Icon(
                              LucideIcons.chevronRight,
                              color: colors.textSecondary,
                            ),
                          ],
                        ),
                        onTap: () => Get.toNamed<void>(
                          viewerRoutePattern.replaceFirst(':id', doc.id),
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
