import 'dart:io';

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
import '../../../../core/services/server_clock.dart';
import '../../../../core/utils/id_gen.dart';
import '../../../../design_system/components/before_after_compare.dart';
import '../../../../design_system/components/empty_state.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_effect_listener.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_state_view.dart';
import '../../../../design_system/components/k_text_field.dart';
import '../../../../design_system/components/k_title_block.dart';
import '../../../../design_system/components/severity_badge.dart';
import '../../../../design_system/components/sla_countdown.dart';
import '../../../../design_system/components/status_chip.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../evidence/domain/entities/evidence_models.dart';
import '../../../evidence/domain/repositories/evidence_repository.dart';
import '../../../inspections/domain/repositories/inspection_repository.dart';
import '../../domain/entities/defect_models.dart';
import '../../domain/repositories/defect_repository.dart';
import '../../domain/state_machine/defect_state_machine.dart';
import '../shared/defect_comments_section.dart';

class FieldReportDefectController extends GetxController {
  FieldReportDefectController(
    this._defects,
    this._inspections,
    this._evidence,
    this._session, {
    required this.inspectionId,
    this.itemId,
    this.roomId,
    String? initialTitle,
    String? initialCategory,
  }) {
    if (initialTitle != null) titleController.text = initialTitle;
    if (initialCategory != null && initialCategory.isNotEmpty) {
      category.value = initialCategory;
    }
  }

  final DefectRepository _defects;
  final InspectionRepository _inspections;
  final EvidenceRepository _evidence;
  final SessionService _session;

  final String inspectionId;
  final String? itemId;
  final String? roomId;

  final titleController = TextEditingController();
  final descController = TextEditingController();
  final severity = 'minor'.obs;
  final category = 'general'.obs;
  final capturedPhotos = <File>[].obs;
  final isSubmitting = false.obs;
  final effects = UiEffectBus();

  void addPhoto(File file) => capturedPhotos.add(file);

  Future<void> submit() async {
    if (isSubmitting.value) return;
    final title = titleController.text.trim();
    if (title.isEmpty) return;

    isSubmitting.value = true;
    final insRes = await _inspections.getInspection(inspectionId);
    final ins = switch (insRes) {
      Ok(:final value) => value,
      Err() => null,
    };
    final defectId = IdGen.v7();
    final orgId = _session.activeOrgId.value ?? '';
    final projectId = ins?.projectId ?? '';
    final unitId = ins?.unitId ?? '';

    final res = await _defects.reportDefect(
      id: defectId,
      organizationId: orgId,
      projectId: projectId,
      unitId: unitId,
      inspectionId: inspectionId,
      roomId: roomId,
      checklistItemId: itemId,
      title: title,
      description: descController.text,
      category: category.value,
      severity: severity.value,
      queueIfOffline: true,
    );

    if (res is Ok<Defect>) {
      for (final file in capturedPhotos) {
        await _evidence.captureAndQueue(
          organizationId: orgId,
          projectId: projectId,
          sourcePath: file.path,
          kind: 'before',
          defectId: defectId,
          inspectionId: inspectionId,
          checklistItemId: itemId,
        );
      }
      isSubmitting.value = false;
      effects.emit(const ShowMessage(MessageKey.savedOnPhone));
      Get.back<void>();
      return;
    }

    isSubmitting.value = false;
    if (res case Err(:final failure)) {
      effects.emit(ShowFailure(failure));
    }
  }

  @override
  void onClose() {
    titleController.dispose();
    descController.dispose();
    effects.dispose();
    super.onClose();
  }
}

class FieldReportDefectPage extends GetView<FieldReportDefectController> {
  const FieldReportDefectPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final localeCode = Localizations.localeOf(context).languageCode;

    return KEffectListener(
      bus: controller.effects,
      messageMapper: (k) => FailureMessages.messageForContext(context, k),
      failureMapper: (f) => FailureMessages.forContext(context, f),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(title: const Text('Report defect')),
        body: ListView(
          padding: const EdgeInsets.all(KSpacing.s16),
          children: [
            KTextField(label: 'Title', controller: controller.titleController),
            const SizedBox(height: KSpacing.s16),
            KTextField(
              label: 'Description',
              controller: controller.descController,
              maxLines: 3,
            ),
            const SizedBox(height: KSpacing.s16),
            Obx(
              () => Wrap(
                spacing: KSpacing.s8,
                children: [
                  for (final s in const ['critical', 'major', 'minor', 'cosmetic'])
                    ChoiceChip(
                      label: Text(s),
                      selected: controller.severity.value == s,
                      onSelected: (_) => controller.severity.value = s,
                    ),
                ],
              ),
            ),
            const SizedBox(height: KSpacing.s24),
            Obx(
              () => KButton(
                label: 'Save defect',
                isLoading: controller.isSubmitting.value,
                onPressed: controller.submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FieldDefectDetailController extends GetxController {
  FieldDefectDetailController(
    this._defects,
    this._evidence,
    this._perms,
    this.defectId,
  );

  final DefectRepository _defects;
  final EvidenceRepository _evidence;
  final PermissionService _perms;
  final String defectId;

  final state = Rx<ViewState<Defect>>(const Loading());
  final evidence = <EvidenceItem>[].obs;
  final events = <DefectEvent>[].obs;
  final comments = <DefectComment>[].obs;
  final isSubmitting = false.obs;
  final effects = UiEffectBus();

  @override
  void onInit() {
    super.onInit();
    _evidence.watchForDefect(defectId).listen(evidence.assignAll);
    load();
  }

  Future<void> load() async {
    state.value = const Loading();
    final res = await _defects.getDefect(defectId);
    final evRes = await _defects.getEvents(defectId);
    if (evRes case Ok(:final value)) events.assignAll(value);
    final cRes = await _defects.listComments(defectId);
    if (cRes case Ok(:final value)) comments.assignAll(value);
    state.value = switch (res) {
      Ok(:final value) => Success(value),
      Err(:final failure) => Failure(failure),
    };
  }

  Future<void> postComment(
    String body,
    List<String> mentions,
    bool internal,
  ) async {
    final d = switch (state.value) {
      Success(:final data) => data,
      _ => null,
    };
    if (d == null) return;
    final session = Get.find<SessionService>();
    final res = await _defects.addComment(
      id: IdGen.v7(),
      organizationId: session.activeOrgId.value ?? '',
      projectId: d.projectId,
      defectId: defectId,
      authorName: session.me.value?.user.name ?? 'Inspector',
      body: body,
      mentions: mentions,
      internal: internal,
      queueIfOffline: true,
    );
    if (res case Ok(:final value)) {
      comments.add(value);
      effects.emit(const ShowMessage(MessageKey.savedOnPhone));
    }
  }

  List<DefectAction> allowedActions(Defect d) =>
      DefectStateMachine.allowedActions(
        d,
        canAssign: false,
        canRepair: false,
        canVerify: _perms.can('repair.verify', d.projectId),
        canClose: false,
        canReopen: _perms.can('defect.reopen', d.projectId),
        canVoid: _perms.can('defect.void', d.projectId),
      );

  Future<void> transition(String action, {String? reason}) async {
    final d = switch (state.value) {
      Success(:final data) => data,
      _ => null,
    };
    if (d == null || isSubmitting.value) return;
    isSubmitting.value = true;
    final res = await _defects.transitionDefect(
      defectId: defectId,
      action: action,
      expectedStatus: d.status,
      payload: {
        if (reason != null && reason.isNotEmpty) 'reason': reason,
      },
      queueIfOffline: true,
    );
    isSubmitting.value = false;
    switch (res) {
      case Ok(:final value):
        state.value = Success(value);
        effects.emit(const ShowMessage(MessageKey.savedOnPhone));
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  @override
  void onClose() {
    effects.dispose();
    super.onClose();
  }
}

class FieldDefectDetailPage extends GetView<FieldDefectDetailController> {
  const FieldDefectDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final clock = Get.find<ServerClock>();
    final localeCode = Localizations.localeOf(context).languageCode;

    return KEffectListener(
      bus: controller.effects,
      messageMapper: (k) => FailureMessages.messageForContext(context, k),
      failureMapper: (f) => FailureMessages.forContext(context, f),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(title: const Text('Defect')),
        body: Obx(
          () => KStateView<Defect>(
            state: controller.state.value,
            onRetry: controller.load,
            builder: (context, d) {
              final deadline =
                  d.deadlineAt != null ? DateTime.tryParse(d.deadlineAt!) : null;
              final actions = controller.allowedActions(d);

              return ListView(
                padding: const EdgeInsets.all(KSpacing.s16),
                children: [
                  KTitleBlock(
                    code: d.code ?? d.title,
                    locationLine: '${d.unitCode ?? d.unitId} · ${d.roomName ?? ''}',
                    status: StatusChip(
                      label: d.status,
                      icon: LucideIcons.circleDot,
                      tone: d.status == 'closed' || d.status == 'verified'
                          ? KStatusTone.success
                          : KStatusTone.warning,
                    ),
                  ),
                  if (deadline != null) ...[
                    const SizedBox(height: KSpacing.s8),
                    SlaCountdown(deadline: deadline, now: clock.now()),
                  ],
                  const SizedBox(height: KSpacing.s16),
                  KSection(
                    title: 'Details',
                    children: [
                      KListRow(title: d.title, supporting: d.description),
                    ],
                  ),
                  if (actions.isNotEmpty) ...[
                    const SizedBox(height: KSpacing.s16),
                    Wrap(
                      spacing: KSpacing.s8,
                      children: [
                        if (actions.contains(DefectAction.reopen))
                          KButton(
                            label: 'Reopen defect',
                            variant: KButtonVariant.secondary,
                            isCompact: true,
                            onPressed: () =>
                                _askReason(context, 'Reopen defect', 'reopen'),
                          ),
                        if (actions.contains(DefectAction.voidDefect))
                          KButton(
                            label: 'Void defect',
                            variant: KButtonVariant.destructive,
                            isCompact: true,
                            onPressed: () =>
                                _askReason(context, 'Void defect', 'void'),
                          ),
                      ],
                    ),
                  ],
                  if (controller.evidence.isNotEmpty) ...[
                    const SizedBox(height: KSpacing.s16),
                    KSection(
                      title: 'Evidence (${controller.evidence.length})',
                      children: [
                        for (final ev in controller.evidence)
                          KListRow(
                            title: '${ev.kind} photo',
                            supporting: ev.hasGps
                                ? 'GPS device-reported · ${ev.syncStatus}'
                                : ev.syncStatus,
                            leading: Icon(
                              LucideIcons.image,
                              color: colors.structural,
                            ),
                            trailing: Icon(
                              LucideIcons.chevronRight,
                              color: colors.textSecondary,
                            ),
                            onTap: () =>
                                Get.toNamed<void>('/field/evidence/${ev.id}'),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: KSpacing.s16),
                  DefectCommentsSection(
                    comments: controller.comments.toList(),
                    allowInternalToggle: true,
                    onSubmit: controller.postComment,
                  ),
                  if (controller.events.isNotEmpty) ...[
                    const SizedBox(height: KSpacing.s16),
                    KSection(
                      title: 'History',
                      children: [
                        for (final e in controller.events)
                          KListRow(
                            title: e.action,
                            supporting: '${e.actorName ?? ''} · ${e.createdAt}',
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
    );
  }

  Future<void> _askReason(
    BuildContext context,
    String title,
    String action,
  ) async {
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: KTextField(label: 'Reason', controller: ctrl),
        actions: [
          KButton(
            label: 'Cancel',
            variant: KButtonVariant.tertiary,
            isCompact: true,
            onPressed: () => Navigator.pop(ctx),
          ),
          KButton(
            label: title,
            isCompact: true,
            onPressed: () {
              if (ctrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              controller.transition(action, reason: ctrl.text.trim());
            },
          ),
        ],
      ),
    );
  }
}

class FieldVerifyQueueController extends GetxController {
  FieldVerifyQueueController(this._defects);
  final DefectRepository _defects;

  final state = Rx<ViewState<List<Defect>>>(const Loading());

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    state.value = const Loading();
    final res = await _defects.listDefects(status: 'ready_for_verification');
    state.value = switch (res) {
      Ok(:final value) => value.isEmpty ? const Empty() : Success(value),
      Err(:final failure) => Failure(failure),
    };
  }
}

class FieldVerifyQueueView extends GetView<FieldVerifyQueueController> {
  const FieldVerifyQueueView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => RefreshIndicator(
        onRefresh: controller.load,
        child: KStateView<List<Defect>>(
          state: controller.state.value,
          onRetry: controller.load,
          emptyBuilder: (_) => const EmptyState(
            icon: LucideIcons.badgeCheck,
            headline: 'Nothing to verify',
            message: 'Repairs submitted by contractors will appear here.',
          ),
          builder: (context, items) => ListView(
            padding: const EdgeInsets.all(KSpacing.s16),
            children: [
              KSection(
                title: 'Ready for verification (${items.length})',
                children: [
                  for (final d in items)
                    KListRow(
                      title: d.title,
                      supporting: '${d.code ?? ''} · ${d.unitCode ?? d.unitId}',
                      trailing: SeverityBadge(
                        severity: switch (d.severity) {
                          'critical' => DefectSeverity.critical,
                          'major' => DefectSeverity.major,
                          'cosmetic' => DefectSeverity.cosmetic,
                          _ => DefectSeverity.minor,
                        },
                        label: d.severity,
                      ),
                      onTap: () =>
                          Get.toNamed<void>('/field/defects/${d.id}/compare'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FieldVerifyCompareController extends GetxController {
  FieldVerifyCompareController(this._defects, this.defectId);
  final DefectRepository _defects;
  final String defectId;

  final state = Rx<ViewState<Defect>>(const Loading());
  final isSubmitting = false.obs;
  final effects = UiEffectBus();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    state.value = const Loading();
    final res = await _defects.getDefect(defectId);
    state.value = switch (res) {
      Ok(:final value) => Success(value),
      Err(:final failure) => Failure(failure),
    };
  }

  Future<void> verify() async {
    final d = switch (state.value) {
      Success(:final data) => data,
      _ => null,
    };
    if (d == null || isSubmitting.value) return;
    isSubmitting.value = true;
    final res = await _defects.transitionDefect(
      defectId: defectId,
      action: 'verify',
      expectedStatus: d.status,
      payload: {'verification_id': IdGen.v7()},
      queueIfOffline: true,
    );
    isSubmitting.value = false;
    switch (res) {
      case Ok():
        effects.emit(const ShowMessage(MessageKey.repairVerified));
        Get.back<void>();
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  Future<void> reject(String reason) async {
    final d = switch (state.value) {
      Success(:final data) => data,
      _ => null,
    };
    if (d == null || isSubmitting.value || reason.trim().length < 10) return;
    isSubmitting.value = true;
    final res = await _defects.transitionDefect(
      defectId: defectId,
      action: 'reject',
      expectedStatus: d.status,
      payload: {
        'verification_id': IdGen.v7(),
        'reason': reason.trim(),
      },
      queueIfOffline: true,
    );
    isSubmitting.value = false;
    switch (res) {
      case Ok():
        effects.emit(const ShowMessage(MessageKey.repairRejected));
        Get.back<void>();
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  @override
  void onClose() {
    effects.dispose();
    super.onClose();
  }
}

class FieldVerifyComparePage extends GetView<FieldVerifyCompareController> {
  const FieldVerifyComparePage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final localeCode = Localizations.localeOf(context).languageCode;

    return KEffectListener(
      bus: controller.effects,
      messageMapper: (k) => FailureMessages.messageForContext(context, k),
      failureMapper: (f) => FailureMessages.forContext(context, f),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(title: const Text('Compare & verify')),
        body: Obx(
          () => KStateView<Defect>(
            state: controller.state.value,
            onRetry: controller.load,
            builder: (context, d) => ListView(
              padding: const EdgeInsets.all(KSpacing.s16),
              children: [
                KTitleBlock(
                  code: d.code ?? d.title,
                  locationLine: d.title,
                ),
                const SizedBox(height: KSpacing.s16),
                BeforeAfterCompare(
                  before: Text(d.description ?? 'Before evidence'),
                  after: Text('Repair attempt #${d.attemptCount + 1}'),
                ),
                const SizedBox(height: KSpacing.s24),
                Row(
                  children: [
                    Expanded(
                      child: KButton(
                        label: 'Reject repair',
                        variant: KButtonVariant.destructive,
                        isLoading: controller.isSubmitting.value,
                        onPressed: () => _showReject(context),
                      ),
                    ),
                    const SizedBox(width: KSpacing.s12),
                    Expanded(
                      child: KButton(
                        label: 'Verify repair',
                        isLoading: controller.isSubmitting.value,
                        onPressed: controller.verify,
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

  Future<void> _showReject(BuildContext context) async {
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject repair'),
        content: KTextField(
          label: 'Reason (min. 10 characters)',
          controller: ctrl,
        ),
        actions: [
          KButton(
            label: 'Cancel',
            variant: KButtonVariant.tertiary,
            isCompact: true,
            onPressed: () => Navigator.pop(ctx),
          ),
          KButton(
            label: 'Reject repair',
            variant: KButtonVariant.destructive,
            isCompact: true,
            onPressed: () {
              if (ctrl.text.trim().length < 10) return;
              Navigator.pop(ctx);
              controller.reject(ctrl.text);
            },
          ),
        ],
      ),
    );
  }
}
