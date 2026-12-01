import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/admin/admin_routes.dart';
import '../../../../core/domain/app_failure.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/domain/ui_effect.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/network/connectivity_guard.dart';
import '../../../../core/security/permission_service.dart';
import '../../../../core/utils/id_gen.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_effect_listener.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_progress_ruler.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_state_view.dart';
import '../../../../design_system/components/k_text_field.dart';
import '../../../../design_system/components/k_title_block.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';
import '../../../documents/domain/entities/document_models.dart';
import '../../../documents/domain/repositories/document_repository.dart';
import '../../../projects/domain/entities/project_models.dart';
import '../../../projects/domain/repositories/project_repository.dart';
import '../../domain/entities/handover_models.dart';
import '../../domain/repositories/handover_repository.dart';
import '../../domain/state_machine/handover_state_machine.dart';
import '../shared/handover_ui_helpers.dart';

/// Controller for `A-HND-02` Prepare & Approve Handover (`M3-01`, `M3-03`).
class AdminHandoverDetailController extends GetxController {
  AdminHandoverDetailController(
    this._handovers,
    this._projects,
    this._documents,
    this._permissions,
    this.unitId, {
    OnlineStatusChecker? onlineChecker,
  }) : _onlineChecker = onlineChecker ?? OnlineStatusChecker();

  final HandoverRepository _handovers;
  final ProjectRepository _projects;
  final DocumentRepository _documents;
  final PermissionService _permissions;
  final String unitId;
  final OnlineStatusChecker _onlineChecker;

  final unit = Rxn<PropertyUnit>();
  final handoverState = Rx<ViewState<Handover?>>(const Loading());
  final documents = <DocumentItem>[].obs;
  final isBusy = false.obs;
  final isGeneratingDoc = false.obs;
  final isOnline = true.obs;
  final draftChecklist = <HandoverChecklistItem>[
    ...Handover.defaultChecklist(),
  ].obs;
  final effects = UiEffectBus();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    handoverState.value = const Loading();
    isOnline.value = await _onlineChecker.isOnline();

    final uRes = await _projects.getUnit(unitId);
    if (uRes case Ok(:final value)) {
      unit.value = value;
    }

    final hRes = await _handovers.getUnitHandover(unitId);
    switch (hRes) {
      case Ok(:final value):
        handoverState.value = Success(value);
        await _loadDocuments(value.id);
      case Err(:final failure):
        if (failure is NotFoundFailure) {
          // Handover not opened yet — render open-handover preparation state.
          handoverState.value = const Success(null);
        } else {
          handoverState.value = Failure(failure);
        }
    }
  }

  Future<void> _loadDocuments(String handoverId) async {
    final res = await _documents.listDocuments(
      resourceType: 'handover',
      resourceId: handoverId,
    );
    if (res case Ok(:final value)) {
      documents.assignAll(value);
    }
  }

  void addDraftChecklistItem(String label) {
    final trimmed = label.trim();
    if (trimmed.isEmpty) return;
    final key = 'item_${draftChecklist.length + 1}_${IdGen.v7().substring(0, 6)}';
    draftChecklist.add(HandoverChecklistItem(id: key, label: trimmed));
  }

  void removeDraftChecklistItem(String id) {
    draftChecklist.removeWhere((c) => c.id == id);
  }

  Future<void> openHandover() async {
    isBusy.value = true;
    final res = await _handovers.openHandover(
      unitId: unitId,
      id: IdGen.v7(),
      checklist: draftChecklist.toList(),
    );
    isBusy.value = false;
    switch (res) {
      case Ok(:final value):
        handoverState.value = Success(value);
        effects.emit(const ShowMessage(MessageKey.handoverOpened));
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  Future<void> toggleChecklistItem(
    HandoverChecklistItem item,
    bool done, {
    String? note,
  }) async {
    final current = _currentHandover;
    if (current == null) return;
    isBusy.value = true;
    final res = await _handovers.updateChecklistItem(
      handoverId: current.id,
      itemKey: item.id,
      done: done,
      note: note ?? item.note,
    );
    isBusy.value = false;
    switch (res) {
      case Ok(:final value):
        handoverState.value = Success(value);
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  Future<void> approveAsPm() async {
    final current = _currentHandover;
    if (current == null) return;
    isOnline.value = await _onlineChecker.isOnline();
    if (!isOnline.value) {
      effects.emit(const ShowFailure(NetworkFailure()));
      return;
    }

    isBusy.value = true;
    final res = await _handovers.transitionHandover(
      handoverId: current.id,
      action: HandoverAction.approvePm,
      expectedStatus: current.status,
    );
    isBusy.value = false;
    switch (res) {
      case Ok(:final value):
        handoverState.value = Success(value);
        effects.emit(const ShowMessage(MessageKey.handoverApproved));
        await _loadDocuments(value.id);
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
        await load();
    }
  }

  Future<void> resumeAfterRejection() async {
    final current = _currentHandover;
    if (current == null) return;
    isBusy.value = true;
    final res = await _handovers.transitionHandover(
      handoverId: current.id,
      action: HandoverAction.resume,
      expectedStatus: current.status,
    );
    isBusy.value = false;
    switch (res) {
      case Ok(:final value):
        handoverState.value = Success(value);
        effects.emit(const ShowMessage(MessageKey.handoverResumed));
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  Future<void> generateHandoverDocument() async {
    final current = _currentHandover;
    if (current == null) return;
    isGeneratingDoc.value = true;
    final genRes = await _documents.generateDocument(
      docType: DocumentType.handoverReport,
      resourceType: 'handover',
      resourceId: current.id,
    );
    switch (genRes) {
      case Err(:final failure):
        isGeneratingDoc.value = false;
        effects.emit(ShowFailure(failure));
      case Ok(:final value):
        final polled = await _documents.pollUntilReady(
          value.documentId,
          versionId: value.versionId,
        );
        isGeneratingDoc.value = false;
        switch (polled) {
          case Ok():
            effects.emit(const ShowMessage(MessageKey.documentReady));
            await _loadDocuments(current.id);
          case Err(:final failure):
            effects.emit(ShowFailure(failure));
        }
    }
  }

  bool canEditChecklist(Handover h) => HandoverStateMachine.canEditChecklist(
        h,
        canPermission: _permissions.can,
      );

  bool canApprovePm(Handover h) =>
      HandoverStateMachine.allowedActions(
        handover: h,
        canPermission: _permissions.can,
      ).contains(HandoverAction.approvePm);

  bool canResume(Handover h) =>
      HandoverStateMachine.allowedActions(
        handover: h,
        canPermission: _permissions.can,
      ).contains(HandoverAction.resume);

  bool canPrepare(String? projectId) =>
      _permissions.can('handover.prepare', projectId);

  bool canGenerateDocument(String? projectId) =>
      _permissions.can('document.generate', projectId);

  Handover? get _currentHandover => switch (handoverState.value) {
        Success(:final data) => data,
        _ => null,
      };

  @override
  void onClose() {
    effects.dispose();
    super.onClose();
  }
}

/// `A-HND-02` Prepare & approve handover screen (`M3-01`, `M3-03`).
class AdminHandoverDetailPage extends GetView<AdminHandoverDetailController> {
  const AdminHandoverDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final isId = Localizations.localeOf(context).languageCode == 'id';

    return KEffectListener(
      bus: controller.effects,
      messageMapper: (k) => FailureMessages.messageForContext(context, k),
      failureMapper: (f) => FailureMessages.forContext(context, f),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          title: Text(isId ? 'Serah terima' : 'Handover'),
        ),
        body: Obx(
          () => RefreshIndicator(
            onRefresh: controller.load,
            child: KStateView<Handover?>(
              state: controller.handoverState.value,
              onRetry: controller.load,
              builder: (context, handover) {
                final u = controller.unit.value;
                final location = u == null
                    ? ''
                    : [
                        if (u.buildingName != null) u.buildingName!,
                        if (u.floorLabel != null) 'Floor ${u.floorLabel}',
                      ].join(', ');

                if (handover == null) {
                  return _OpenHandoverBody(
                    unitCode: u?.code ?? controller.unitId,
                    locationLine: location,
                    projectId: u?.projectId,
                    controller: controller,
                  );
                }

                final canEdit = controller.canEditChecklist(handover);
                final canPm = controller.canApprovePm(handover);
                final canResume = controller.canResume(handover);

                return ListView(
                  padding: const EdgeInsets.all(KSpacing.s16),
                  children: [
                    KTitleBlock(
                      code: u?.code ?? handover.unitId,
                      locationLine: location,
                      status: HandoverUiHelpers.statusChip(
                        handover.status,
                        isId: isId,
                      ),
                    ),
                    if (handover.hasResetNotice) ...[
                      const SizedBox(height: KSpacing.s16),
                      HandoverResetBanner(reason: handover.statusReason!),
                    ],
                    const SizedBox(height: KSpacing.s16),
                    HandoverEligibilitySection(
                      eligibility: handover.eligibility,
                      onReasonTap: (code) {
                        if (code == 'blocking_defects_open') {
                          Get.toNamed<void>(AdminRoutes.defects);
                        } else if (code == 'no_approved_inspection' ||
                            code == 'latest_inspection_not_approved') {
                          Get.toNamed<void>(
                            AdminRoutes.unitDetail
                                .replaceFirst(':unitId', handover.unitId),
                          );
                        }
                      },
                    ),
                    const SizedBox(height: KSpacing.s16),
                    KSection(
                      title: isId
                          ? 'Daftar periksa serah terima'
                          : 'Handover checklist',
                      children: [
                        if (handover.checklist.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.all(KSpacing.s16),
                            child: KProgressRuler(
                              current: handover.completedChecklistCount,
                              total: handover.checklist.length,
                              summaryLabel:
                                  '${handover.completedChecklistCount} / ${handover.checklist.length} ${isId ? "selesai" : "completed"}',
                              semanticsLabel:
                                  '${handover.completedChecklistCount} of ${handover.checklist.length} checklist items completed',
                            ),
                          ),
                        for (final item in handover.checklist)
                          KListRow(
                            key: ValueKey('chk_${item.id}'),
                            title: item.label,
                            supporting: item.note.isNotEmpty ? item.note : null,
                            leading: Checkbox(
                              value: item.done,
                              onChanged: canEdit && !controller.isBusy.value
                                  ? (val) => controller.toggleChecklistItem(
                                        item,
                                        val ?? false,
                                      )
                                  : null,
                            ),
                            trailing: canEdit
                                ? IconButton(
                                    tooltip: isId ? 'Tambah catatan' : 'Edit note',
                                    icon: Icon(
                                      LucideIcons.pencil,
                                      size: 18,
                                      color: colors.textSecondary,
                                    ),
                                    onPressed: () =>
                                        _showNoteDialog(context, item),
                                  )
                                : null,
                            onTap: canEdit && !controller.isBusy.value
                                ? () => controller.toggleChecklistItem(
                                      item,
                                      !item.done,
                                    )
                                : null,
                          ),
                      ],
                    ),
                    const SizedBox(height: KSpacing.s16),
                    HandoverApprovalsSection(approvals: handover.approvals),
                    const SizedBox(height: KSpacing.s16),
                    KSection(
                      title: isId ? 'Dokumen serah terima' : 'Handover documents',
                      trailing: controller.canGenerateDocument(handover.projectId)
                          ? KButton(
                              label: isId ? 'Buat PDF' : 'Generate PDF',
                              variant: KButtonVariant.tertiary,
                              isCompact: true,
                              isLoading: controller.isGeneratingDoc.value,
                              onPressed: controller.isGeneratingDoc.value
                                  ? null
                                  : controller.generateHandoverDocument,
                            )
                          : null,
                      children: [
                        if (controller.documents.isEmpty)
                          KListRow(
                            title: isId
                                ? 'Belum ada dokumen'
                                : 'No documents generated yet',
                            supporting: isId
                                ? 'Draf PDF dibuat otomatis setelah persetujuan PM.'
                                : 'A draft PDF is generated automatically after PM approval.',
                            leading: Icon(
                              LucideIcons.fileText,
                              color: colors.textSecondary,
                            ),
                          )
                        else
                          for (final doc in controller.documents)
                            KListRow(
                              key: ValueKey('doc_${doc.id}'),
                              title: doc.number,
                              supporting: doc.latestVersion != null
                                  ? 'v${doc.latestVersion!.versionNo} · ${doc.latestVersion!.status.wireValue}'
                                  : doc.docType,
                              leading: Icon(
                                LucideIcons.fileText,
                                color: colors.structural,
                              ),
                              trailing: Icon(
                                LucideIcons.chevronRight,
                                color: colors.textSecondary,
                              ),
                              onTap: () => Get.toNamed<void>(
                                AdminRoutes.documentViewer
                                    .replaceFirst(':id', doc.id),
                              ),
                            ),
                      ],
                    ),
                    const SizedBox(height: KSpacing.s24),
                    if (canPm) ...[
                      if (!controller.isOnline.value)
                        Padding(
                          padding: const EdgeInsets.only(bottom: KSpacing.s8),
                          child: Text(
                            isId
                                ? 'Hubungkan ke internet untuk menyetujui serah terima.'
                                : 'Connect to the internet to approve handover.',
                            style: type.caption.copyWith(
                              color: colors.warningText,
                            ),
                          ),
                        ),
                      KButton(
                        label: isId
                            ? 'Setujui sebagai Project Manager'
                            : 'Approve as project manager',
                        icon: LucideIcons.badgeCheck,
                        isLoading: controller.isBusy.value,
                        onPressed:
                            controller.isOnline.value && !controller.isBusy.value
                                ? controller.approveAsPm
                                : null,
                      ),
                    ],
                    if (canResume)
                      KButton(
                        label: isId
                            ? 'Lanjutkan persiapan'
                            : 'Resume preparation',
                        icon: LucideIcons.rotateCcw,
                        isLoading: controller.isBusy.value,
                        onPressed: controller.isBusy.value
                            ? null
                            : controller.resumeAfterRejection,
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showNoteDialog(
    BuildContext context,
    HandoverChecklistItem item,
  ) async {
    final ctrl = TextEditingController(text: item.note);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(item.label),
        content: KTextField(
          label: 'Note',
          controller: ctrl,
          maxLines: 3,
        ),
        actions: [
          KButton(
            label: 'Cancel',
            variant: KButtonVariant.tertiary,
            isCompact: true,
            onPressed: () => Navigator.pop(ctx),
          ),
          KButton(
            label: 'Save note',
            isCompact: true,
            onPressed: () {
              Navigator.pop(ctx);
              controller.toggleChecklistItem(item, item.done, note: ctrl.text);
            },
          ),
        ],
      ),
    );
  }
}

class _OpenHandoverBody extends StatelessWidget {
  const _OpenHandoverBody({
    required this.unitCode,
    required this.locationLine,
    required this.projectId,
    required this.controller,
  });

  final String unitCode;
  final String locationLine;
  final String? projectId;
  final AdminHandoverDetailController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final isId = Localizations.localeOf(context).languageCode == 'id';
    final canPrepare = controller.canPrepare(projectId);

    return ListView(
      padding: const EdgeInsets.all(KSpacing.s16),
      children: [
        KTitleBlock(
          code: unitCode,
          locationLine: locationLine,
        ),
        const SizedBox(height: KSpacing.s16),
        KSection(
          title: isId
              ? 'Daftar periksa awal serah terima'
              : 'Initial handover checklist',
          trailing: canPrepare
              ? KButton(
                  label: isId ? 'Tambah item' : 'Add item',
                  variant: KButtonVariant.tertiary,
                  isCompact: true,
                  onPressed: () => _showAddItem(context),
                )
              : null,
          children: [
            for (final item in controller.draftChecklist)
              KListRow(
                key: ValueKey('draft_${item.id}'),
                title: item.label,
                leading: Icon(
                  LucideIcons.checkSquare,
                  color: colors.structural,
                ),
                trailing: canPrepare
                    ? IconButton(
                        tooltip: isId ? 'Hapus item' : 'Remove item',
                        icon: Icon(
                          LucideIcons.trash2,
                          size: 18,
                          color: colors.textSecondary,
                        ),
                        onPressed: () =>
                            controller.removeDraftChecklistItem(item.id),
                      )
                    : null,
              ),
          ],
        ),
        const SizedBox(height: KSpacing.s24),
        if (canPrepare)
          KButton(
            label: isId ? 'Buka serah terima' : 'Open handover',
            icon: LucideIcons.keyRound,
            isLoading: controller.isBusy.value,
            onPressed: controller.isBusy.value ? null : controller.openHandover,
          ),
      ],
    );
  }

  Future<void> _showAddItem(BuildContext context) async {
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add checklist item'),
        content: KTextField(label: 'Item label', controller: ctrl),
        actions: [
          KButton(
            label: 'Cancel',
            variant: KButtonVariant.tertiary,
            isCompact: true,
            onPressed: () => Navigator.pop(ctx),
          ),
          KButton(
            label: 'Add item',
            isCompact: true,
            onPressed: () {
              if (ctrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              controller.addDraftChecklistItem(ctrl.text);
            },
          ),
        ],
      ),
    );
  }
}
