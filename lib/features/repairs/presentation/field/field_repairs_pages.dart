import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/domain/enums.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/domain/ui_effect.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/security/session_service.dart';
import '../../../../core/services/server_clock.dart';
import '../../../../core/utils/id_gen.dart';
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
import '../../../defects/domain/entities/defect_models.dart';
import '../../../defects/domain/repositories/defect_repository.dart';
import '../../../evidence/domain/entities/evidence_models.dart';
import '../../../evidence/domain/repositories/evidence_repository.dart';

class FieldRepairTasksController extends GetxController {
  FieldRepairTasksController(this._defects);
  final DefectRepository _defects;

  final state = Rx<ViewState<List<Defect>>>(const Loading());

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    state.value = const Loading();
    final res = await _defects.listDefects(
      status: 'assigned,in_progress,rejected',
    );
    state.value = switch (res) {
      Ok(:final value) => value.isEmpty ? const Empty() : Success(value),
      Err(:final failure) => Failure(failure),
    };
  }
}

class FieldRepairTasksView extends GetView<FieldRepairTasksController> {
  const FieldRepairTasksView({super.key});

  @override
  Widget build(BuildContext context) {
    final clock = Get.find<ServerClock>();
    return Obx(
      () => RefreshIndicator(
        onRefresh: controller.load,
        child: KStateView<List<Defect>>(
          state: controller.state.value,
          onRetry: controller.load,
          emptyBuilder: (_) => const EmptyState(
            icon: LucideIcons.wrench,
            headline: 'No repair tasks assigned to you',
            message: 'Assigned defects will appear here.',
          ),
          builder: (context, items) => ListView(
            padding: const EdgeInsets.all(KSpacing.s16),
            children: [
              KSection(
                title: 'Repair tasks (${items.length})',
                children: [
                  for (final d in items)
                    KListRow(
                      title: d.title,
                      supporting: '${d.unitCode ?? d.unitId} · ${d.status}',
                      trailing: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          SeverityBadge(
                            severity: switch (d.severity) {
                              'critical' => DefectSeverity.critical,
                              'major' => DefectSeverity.major,
                              'cosmetic' => DefectSeverity.cosmetic,
                              _ => DefectSeverity.minor,
                            },
                            label: d.severity,
                          ),
                          if (d.deadlineAt != null) ...[
                            const SizedBox(height: KSpacing.s4),
                            SlaCountdown(
                              deadline: DateTime.parse(d.deadlineAt!),
                              now: clock.now(),
                            ),
                          ],
                        ],
                      ),
                      onTap: () => Get.toNamed<void>('/field/tasks/${d.id}'),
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

class FieldRepairTaskController extends GetxController {
  FieldRepairTaskController(
    this._defects,
    this._evidence,
    this._session,
    this.defectId,
  );

  final DefectRepository _defects;
  final EvidenceRepository _evidence;
  final SessionService _session;
  final String defectId;

  final state = Rx<ViewState<Defect>>(const Loading());
  final noteController = TextEditingController();
  final afterPhotos = <File>[].obs;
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

  Future<void> startOrResume() async {
    final d = switch (state.value) {
      Success(:final data) => data,
      _ => null,
    };
    if (d == null || isSubmitting.value) return;
    final action = d.status == 'rejected' ? 'resume_repair' : 'start_repair';
    isSubmitting.value = true;
    final res = await _defects.transitionDefect(
      defectId: defectId,
      action: action,
      expectedStatus: d.status,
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

  Future<void> addProgress() async {
    final d = switch (state.value) {
      Success(:final data) => data,
      _ => null,
    };
    if (d == null || isSubmitting.value) return;
    isSubmitting.value = true;
    final res = await _defects.transitionDefect(
      defectId: defectId,
      action: 'add_progress',
      expectedStatus: d.status,
      payload: {
        'submission_id': IdGen.v7(),
        'note': noteController.text.trim(),
      },
      queueIfOffline: true,
    );
    isSubmitting.value = false;
    switch (res) {
      case Ok():
        noteController.clear();
        effects.emit(const ShowMessage(MessageKey.savedOnPhone));
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  Future<void> submitRepair() async {
    final d = switch (state.value) {
      Success(:final data) => data,
      _ => null,
    };
    if (d == null || isSubmitting.value) return;
    isSubmitting.value = true;

    final orgId = _session.activeOrgId.value ?? '';
    for (final f in afterPhotos) {
      await _evidence.captureAndQueue(
        organizationId: orgId,
        projectId: d.projectId,
        sourcePath: f.path,
        kind: 'after',
        defectId: defectId,
      );
    }

    final res = await _defects.transitionDefect(
      defectId: defectId,
      action: 'submit_repair',
      expectedStatus: d.status,
      payload: {
        'submission_id': IdGen.v7(),
        'note': noteController.text.trim(),
      },
      queueIfOffline: true,
    );
    isSubmitting.value = false;
    switch (res) {
      case Ok(:final value):
        state.value = Success(value);
        effects.emit(const ShowMessage(MessageKey.savedOnPhone));
        Get.back<void>();
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  @override
  void onClose() {
    noteController.dispose();
    effects.dispose();
    super.onClose();
  }
}

class FieldRepairTaskPage extends GetView<FieldRepairTaskController> {
  const FieldRepairTaskPage({super.key});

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
        appBar: AppBar(title: const Text('Repair task')),
        body: Obx(
          () => KStateView<Defect>(
            state: controller.state.value,
            onRetry: controller.load,
            builder: (context, d) => ListView(
              padding: const EdgeInsets.all(KSpacing.s16),
              children: [
                KTitleBlock(
                  code: d.code ?? d.title,
                  locationLine: '${d.unitCode ?? d.unitId} · ${d.roomName ?? ''}',
                  status: StatusChip(
                    label: d.status,
                    icon: LucideIcons.circleDot,
                    tone: d.status == 'rejected'
                        ? KStatusTone.danger
                        : KStatusTone.info,
                  ),
                ),
                const SizedBox(height: KSpacing.s16),
                KSection(
                  title: 'Description',
                  children: [
                    KListRow(title: d.title, supporting: d.description),
                  ],
                ),
                const SizedBox(height: KSpacing.s16),
                if (d.status == 'assigned' || d.status == 'rejected')
                  KButton(
                    label: d.status == 'rejected'
                        ? 'Resume repair'
                        : 'Start repair',
                    isLoading: controller.isSubmitting.value,
                    onPressed: controller.startOrResume,
                  ),
                if (d.status == 'in_progress') ...[
                  KButton(
                    label: 'Capture after photo (with before ghost)',
                    icon: LucideIcons.camera,
                    variant: KButtonVariant.secondary,
                    onPressed: () async {
                      final result = await Get.toNamed<dynamic>(
                        '/field/evidence/capture',
                        arguments: const <String, dynamic>{
                          'ghostOverlayUrl': '',
                        },
                      );
                      if (result is List<EvidenceDraft>) {
                        for (final draft in result) {
                          controller.afterPhotos.add(File(draft.sourcePath));
                        }
                      }
                    },
                  ),
                  const SizedBox(height: KSpacing.s12),
                  KTextField(
                    label: 'Repair note',
                    controller: controller.noteController,
                    maxLines: 3,
                  ),
                  const SizedBox(height: KSpacing.s16),
                  Row(
                    children: [
                      Expanded(
                        child: KButton(
                          label: 'Add progress',
                          variant: KButtonVariant.secondary,
                          isLoading: controller.isSubmitting.value,
                          onPressed: controller.addProgress,
                        ),
                      ),
                      const SizedBox(width: KSpacing.s12),
                      Expanded(
                        child: KButton(
                          label: 'Submit repair',
                          isLoading: controller.isSubmitting.value,
                          onPressed: controller.submitRepair,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
