import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/field/field_routes.dart';
import '../../../../core/domain/app_failure.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/domain/ui_effect.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/network/connectivity_guard.dart';
import '../../../../core/security/permission_service.dart';
import '../../../../core/security/session_service.dart';
import '../../../../design_system/components/empty_state.dart';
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

/// Controller for `F-HND-01` (Inspector) & `F-HND-02` (Unit Owner) handover screens.
class FieldHandoverController extends GetxController {
  FieldHandoverController(
    this._handovers,
    this._projects,
    this._documents,
    this._permissions,
    this._session,
    this.unitId, {
    OnlineStatusChecker? onlineChecker,
  }) : _onlineChecker = onlineChecker ?? OnlineStatusChecker();

  final HandoverRepository _handovers;
  final ProjectRepository _projects;
  final DocumentRepository _documents;
  final PermissionService _permissions;
  final SessionService _session;
  final String unitId;
  final OnlineStatusChecker _onlineChecker;

  final unit = Rxn<PropertyUnit>();
  final state = Rx<ViewState<Handover>>(const Loading());
  final handoverDoc = Rxn<DocumentItem>();
  final isOnline = true.obs;
  final isSubmitting = false.obs;
  final effects = UiEffectBus();

  String get signerName => _session.me.value?.user.name ?? 'User';

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    state.value = const Loading();
    isOnline.value = await _onlineChecker.isOnline();

    final uRes = await _projects.getUnit(unitId);
    if (uRes case Ok(:final value)) {
      unit.value = value;
    }

    final hRes = await _handovers.getUnitHandover(unitId);
    switch (hRes) {
      case Ok(:final value):
        state.value = Success(value);
        await _loadLatestHandoverDoc(value.id);
      case Err(:final failure):
        if (failure is NotFoundFailure) {
          state.value = const Empty();
        } else {
          state.value = Failure(failure);
        }
    }
  }

  Future<void> _loadLatestHandoverDoc(String handoverId) async {
    final dRes = await _documents.listDocuments(
      resourceType: 'handover',
      resourceId: handoverId,
      docType: DocumentType.handoverReport,
    );
    if (dRes case Ok(:final value)) {
      handoverDoc.value = value.isNotEmpty ? value.first : null;
    }
  }

  bool canInspectorApprove(Handover h) {
    final actions = HandoverStateMachine.allowedActions(
      handover: h,
      canPermission: _permissions.can,
    );
    return actions.contains(HandoverAction.approveInspector);
  }

  bool canOwnerDecide(Handover h) {
    final actions = HandoverStateMachine.allowedActions(
      handover: h,
      canPermission: _permissions.can,
      isUnitOwner: _permissions.can('handover.owner.decide', h.projectId),
    );
    return actions.contains(HandoverAction.accept) ||
        actions.contains(HandoverAction.reject);
  }

  Future<void> submitInspectorApproval(String signaturePngBase64) async {
    final current = _currentHandover;
    if (current == null) return;
    isOnline.value = await _onlineChecker.isOnline();
    if (!isOnline.value) {
      effects.emit(const ShowFailure(NetworkFailure()));
      return;
    }
    isSubmitting.value = true;
    final res = await _handovers.transitionHandover(
      handoverId: current.id,
      action: HandoverAction.approveInspector,
      expectedStatus: current.status,
      signaturePngBase64: signaturePngBase64,
    );
    isSubmitting.value = false;
    switch (res) {
      case Ok(:final value):
        state.value = Success(value);
        effects.emit(const ShowMessage(MessageKey.handoverApproved));
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
        await load();
    }
  }

  Future<void> submitOwnerAccept(String signaturePngBase64) async {
    final current = _currentHandover;
    final docVer = handoverDoc.value?.latestReadyVersion;
    if (current == null || docVer == null) return;
    isOnline.value = await _onlineChecker.isOnline();
    if (!isOnline.value) {
      effects.emit(const ShowFailure(NetworkFailure()));
      return;
    }
    isSubmitting.value = true;
    final res = await _handovers.transitionHandover(
      handoverId: current.id,
      action: HandoverAction.accept,
      expectedStatus: current.status,
      documentVersionId: docVer.id,
      signaturePngBase64: signaturePngBase64,
    );
    isSubmitting.value = false;
    switch (res) {
      case Ok(:final value):
        state.value = Success(value);
        effects.emit(const ShowMessage(MessageKey.handoverAccepted));
        await _loadLatestHandoverDoc(value.id);
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
        await load();
    }
  }

  Future<void> submitOwnerReject(String reason) async {
    final current = _currentHandover;
    if (current == null || reason.trim().isEmpty) return;
    isOnline.value = await _onlineChecker.isOnline();
    if (!isOnline.value) {
      effects.emit(const ShowFailure(NetworkFailure()));
      return;
    }
    isSubmitting.value = true;
    final res = await _handovers.transitionHandover(
      handoverId: current.id,
      action: HandoverAction.reject,
      expectedStatus: current.status,
      documentVersionId: handoverDoc.value?.latestReadyVersion?.id,
      reason: reason.trim(),
    );
    isSubmitting.value = false;
    switch (res) {
      case Ok(:final value):
        state.value = Success(value);
        effects.emit(const ShowMessage(MessageKey.handoverRejected));
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
        await load();
    }
  }

  Handover? get _currentHandover => switch (state.value) {
        Success(:final data) => data,
        _ => null,
      };

  @override
  void onClose() {
    effects.dispose();
    super.onClose();
  }
}

/// `F-HND-01` (Inspector) & `F-HND-02` (Owner) handover review screen.
class FieldHandoverPage extends GetView<FieldHandoverController> {
  const FieldHandoverPage({super.key});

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
            child: KStateView<Handover>(
              state: controller.state.value,
              onRetry: controller.load,
              emptyBuilder: (_) => EmptyState(
                icon: LucideIcons.keyRound,
                headline: isId
                    ? 'Serah terima belum dibuka'
                    : 'Handover not opened yet',
                message: isId
                    ? 'Project Manager akan membuka proses serah terima setelah inspeksi siap.'
                    : 'Your project manager will open handover once the unit is ready.',
              ),
              builder: (context, handover) {
                final u = controller.unit.value;
                final location = u == null
                    ? ''
                    : [
                        if (u.buildingName != null) u.buildingName!,
                        if (u.floorLabel != null) 'Floor ${u.floorLabel}',
                      ].join(', ');
                final doc = controller.handoverDoc.value;
                final readyVer = doc?.latestReadyVersion;
                final canInspect = controller.canInspectorApprove(handover);
                final canOwner = controller.canOwnerDecide(handover);
                final online = controller.isOnline.value;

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
                    ),
                    const SizedBox(height: KSpacing.s16),
                    if (handover.checklist.isNotEmpty) ...[
                      KSection(
                        title: isId
                            ? 'Daftar periksa serah terima'
                            : 'Handover checklist',
                        children: [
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
                              key: ValueKey('f_chk_${item.id}'),
                              title: item.label,
                              supporting:
                                  item.note.isNotEmpty ? item.note : null,
                              leading: Icon(
                                item.done
                                    ? LucideIcons.checkCircle2
                                    : LucideIcons.circle,
                                color: item.done
                                    ? colors.successText
                                    : colors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: KSpacing.s16),
                    ],
                    if (doc != null) ...[
                      KSection(
                        title: isId ? 'Dokumen serah terima' : 'Handover document',
                        children: [
                          KListRow(
                            title: doc.number,
                            supporting: readyVer != null
                                ? 'v${readyVer.versionNo} · ${isId ? "Siap ditinjau" : "Ready for review"}'
                                : (isId
                                    ? 'Sedang dibuat...'
                                    : 'Generating document...'),
                            leading: Icon(
                              LucideIcons.fileText,
                              color: colors.structural,
                            ),
                            trailing: Icon(
                              LucideIcons.chevronRight,
                              color: colors.textSecondary,
                            ),
                            onTap: () => Get.toNamed<void>(
                              FieldRoutes.documentViewer
                                  .replaceFirst(':id', doc.id),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: KSpacing.s16),
                    ],
                    HandoverApprovalsSection(approvals: handover.approvals),
                    const SizedBox(height: KSpacing.s24),
                    if (canInspect) ...[
                      if (!online)
                        Padding(
                          padding: const EdgeInsets.only(bottom: KSpacing.s8),
                          child: Text(
                            isId
                                ? 'Hubungkan ke internet untuk menyetujui'
                                : 'Connect to approve',
                            style: type.caption.copyWith(
                              color: colors.warningText,
                            ),
                          ),
                        ),
                      KButton(
                        label: isId
                            ? 'Setujui serah terima'
                            : 'Approve handover',
                        icon: LucideIcons.penTool,
                        isLoading: controller.isSubmitting.value,
                        onPressed: online &&
                                handover.eligibility.passed &&
                                !controller.isSubmitting.value
                            ? () => _openSignAndSubmit(
                                  context,
                                  isInspector: true,
                                  documentContext:
                                      'Unit ${u?.code ?? handover.unitId}',
                                )
                            : null,
                      ),
                    ],
                    if (canOwner) ...[
                      if (!online)
                        Padding(
                          padding: const EdgeInsets.only(bottom: KSpacing.s8),
                          child: Text(
                            isId
                                ? 'Hubungkan ke internet untuk menandatangani'
                                : 'Connect to the internet to sign',
                            style: type.caption.copyWith(
                              color: colors.warningText,
                            ),
                          ),
                        )
                      else if (!handover.eligibility.passed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: KSpacing.s8),
                          child: Text(
                            isId
                                ? 'Penerimaan terblokir sampai semua syarat kelayakan terpenuhi.'
                                : 'Acceptance is blocked until all eligibility rules pass.',
                            style: type.caption.copyWith(
                              color: colors.dangerText,
                            ),
                          ),
                        )
                      else if (readyVer == null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: KSpacing.s8),
                          child: Text(
                            isId
                                ? 'Menunggu dokumen draf serah terima selesai dibuat.'
                                : 'Waiting for the handover draft document to finish generating.',
                            style: type.caption.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      KButton(
                        label: isId ? 'Terima unit' : 'Accept unit',
                        icon: LucideIcons.penTool,
                        isLoading: controller.isSubmitting.value,
                        onPressed: online &&
                                handover.eligibility.passed &&
                                readyVer != null &&
                                !controller.isSubmitting.value
                            ? () => _openSignAndSubmit(
                                  context,
                                  isInspector: false,
                                  documentContext:
                                      '${doc!.number} · v${readyVer.versionNo}',
                                )
                            : null,
                      ),
                      const SizedBox(height: KSpacing.s12),
                      KButton(
                        label: isId
                            ? 'Tolak dengan alasan'
                            : 'Reject with reason',
                        icon: LucideIcons.xCircle,
                        variant: KButtonVariant.destructive,
                        onPressed: online && !controller.isSubmitting.value
                            ? () => _showRejectDialog(context)
                            : null,
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openSignAndSubmit(
    BuildContext context, {
    required bool isInspector,
    required String documentContext,
  }) async {
    final result = await Get.toNamed<dynamic>(
      FieldRoutes.handoverSign.replaceFirst(':unitId', controller.unitId),
      arguments: {
        'signerName': controller.signerName,
        'documentContext': documentContext,
        'actionLabel': isInspector ? 'Sign and approve' : 'Sign and accept',
      },
    );
    if (result is String && result.isNotEmpty) {
      if (isInspector) {
        await controller.submitInspectorApproval(result);
      } else {
        await controller.submitOwnerAccept(result);
      }
    }
  }

  Future<void> _showRejectDialog(BuildContext context) async {
    final isId = Localizations.localeOf(context).languageCode == 'id';
    final reasonCtrl = TextEditingController();
    String? errorText;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(isId ? 'Tolak serah terima' : 'Reject handover'),
          content: KTextField(
            label: isId ? 'Alasan penolakan' : 'Rejection reason',
            helperText: isId
                ? 'Jelaskan hal yang perlu diperbaiki sebelum serah terima.'
                : 'Explain what needs to be resolved before handover.',
            errorText: errorText,
            controller: reasonCtrl,
            maxLines: 3,
          ),
          actions: [
            KButton(
              label: isId ? 'Batal' : 'Cancel',
              variant: KButtonVariant.tertiary,
              isCompact: true,
              onPressed: () => Navigator.pop(ctx),
            ),
            KButton(
              label: isId ? 'Tolak serah terima' : 'Reject handover',
              variant: KButtonVariant.destructive,
              isCompact: true,
              onPressed: () {
                if (reasonCtrl.text.trim().length < 5) {
                  setState(() {
                    errorText = isId
                        ? 'Masukkan alasan minimal 5 karakter.'
                        : 'Enter a reason of at least 5 characters.';
                  });
                  return;
                }
                Navigator.pop(ctx);
                controller.submitOwnerReject(reasonCtrl.text);
              },
            ),
          ],
        ),
      ),
    );
  }
}
