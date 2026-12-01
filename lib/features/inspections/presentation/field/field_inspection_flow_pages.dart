import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/domain/result.dart';
import '../../../../core/domain/ui_effect.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/security/permission_service.dart';
import '../../../../core/security/session_service.dart';
import '../../../../core/utils/id_gen.dart';
import '../../../../design_system/components/k_answer_control.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_effect_listener.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_progress_ruler.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_state_view.dart';
import '../../../../design_system/components/k_title_block.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';
import '../../../templates/domain/entities/template_models.dart';
import '../../../templates/domain/repositories/template_repository.dart';
import '../../domain/entities/inspection_models.dart';
import '../../domain/repositories/inspection_repository.dart';

class FieldInspectionController extends GetxController {
  FieldInspectionController(
    this._inspections,
    this._templates,
    this._session,
    this._perms,
    this.inspectionId,
  );

  final InspectionRepository _inspections;
  final TemplateRepository _templates;
  final SessionService _session;
  final PermissionService _perms;
  final String inspectionId;

  final state = Rx<ViewState<Inspection>>(const Loading());
  final template = Rxn<TemplateVersion>();
  final answers = <String, String>{}.obs;
  final notes = <String, String>{}.obs;
  final responseIds = <String, String>{}.obs;
  final selectedCategoryIndex = 0.obs;
  final isSubmitting = false.obs;
  final submittedMoment = false.obs;
  final effects = UiEffectBus();

  StreamSubscription<List<ChecklistResponse>>? _respSub;

  @override
  void onInit() {
    super.onInit();
    _respSub = _inspections.watchLocalResponses(inspectionId).listen((rows) {
      for (final r in rows) {
        responseIds[r.checklistItemId] = r.id;
        if (r.result != null) answers[r.checklistItemId] = r.result!;
        if (r.note != null) notes[r.checklistItemId] = r.note!;
      }
    });
    load();
  }

  Future<void> load() async {
    state.value = const Loading();
    final res = await _inspections.getInspection(inspectionId);
    switch (res) {
      case Err(:final failure):
        state.value = Failure(failure);
        return;
      case Ok(:final value):
        for (final r in value.responses) {
          responseIds[r.checklistItemId] = r.id;
          if (r.result != null) answers[r.checklistItemId] = r.result!;
          if (r.note != null) notes[r.checklistItemId] = r.note!;
        }
        state.value = Success(value);
        final tvRes = await _templates.getTemplateVersion(value.templateVersionId);
        if (tvRes case Ok(:final value)) {
          template.value = value;
        }
    }
  }

  List<TemplateItem> visibleItems(TemplateCategory cat) => cat.items
      .where((item) => TemplateConditionEvaluator.isVisible(item, answers))
      .toList();

  int get totalVisibleItems {
    final tv = template.value;
    if (tv == null) return 0;
    var count = 0;
    for (final c in tv.categories) {
      count += visibleItems(c).length;
    }
    return count;
  }

  int get answeredCount {
    final tv = template.value;
    if (tv == null) return 0;
    var count = 0;
    for (final c in tv.categories) {
      for (final item in visibleItems(c)) {
        if (answers.containsKey(item.id)) count++;
      }
    }
    return count;
  }

  List<TemplateItem> get missingRequiredItems {
    final tv = template.value;
    if (tv == null) return const [];
    final missing = <TemplateItem>[];
    for (final c in tv.categories) {
      for (final item in visibleItems(c)) {
        if (item.required && !answers.containsKey(item.id)) {
          missing.add(item);
        }
      }
    }
    return missing;
  }

  Future<void> startOrResume() async {
    final ins = switch (state.value) {
      Success(:final data) => data,
      _ => null,
    };
    if (ins == null || isSubmitting.value) return;
    final action = ins.status == 'returned' ? 'resume' : 'start';
    isSubmitting.value = true;
    final res = await _inspections.transitionInspection(
      inspectionId: inspectionId,
      action: action,
      expectedStatus: ins.status,
      queueIfOffline: true,
    );
    isSubmitting.value = false;
    switch (res) {
      case Ok(:final value):
        state.value = Success(value);
        Get.toNamed<void>('/field/inspections/$inspectionId/checklist');
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  Future<void> setAnswer(TemplateItem item, ChecklistAnswer ans) async {
    final ins = switch (state.value) {
      Success(:final data) => data,
      _ => null,
    };
    if (ins == null) return;
    answers[item.id] = ans.name;
    final respId = responseIds[item.id] ?? IdGen.v7();
    responseIds[item.id] = respId;

    await _inspections.saveChecklistResponse(
      id: respId,
      organizationId: _session.activeOrgId.value ?? '',
      projectId: ins.projectId,
      inspectionId: inspectionId,
      checklistItemId: item.id,
      value: {'result': ans.name},
      note: notes[item.id],
      queueSync: true,
    );
  }

  Future<void> submitInspection() async {
    final ins = switch (state.value) {
      Success(:final data) => data,
      _ => null,
    };
    if (ins == null || isSubmitting.value) return;
    if (missingRequiredItems.isNotEmpty) return;

    isSubmitting.value = true;
    final res = await _inspections.transitionInspection(
      inspectionId: inspectionId,
      action: 'submit',
      expectedStatus: ins.status,
      queueIfOffline: true,
    );
    isSubmitting.value = false;
    switch (res) {
      case Ok(:final value):
        state.value = Success(value);
        submittedMoment.value = true;
        effects.emit(const ShowMessage(MessageKey.inspectionSubmitted));
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  bool canPerform(Inspection ins) =>
      _perms.can('inspection.perform', ins.projectId);

  @override
  void onClose() {
    _respSub?.cancel();
    effects.dispose();
    super.onClose();
  }
}

class FieldInspectionOverviewPage extends GetView<FieldInspectionController> {
  const FieldInspectionOverviewPage({super.key});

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
        appBar: AppBar(title: const Text('Inspection')),
        body: Obx(
          () => KStateView<Inspection>(
            state: controller.state.value,
            onRetry: controller.load,
            builder: (context, ins) {
              final total = controller.totalVisibleItems;
              final answered = controller.answeredCount;
              return ListView(
                padding: const EdgeInsets.all(KSpacing.s16),
                children: [
                  KTitleBlock(
                    code: ins.unitCode ?? ins.unitId,
                    locationLine: [
                      if (ins.buildingName != null) ins.buildingName!,
                      if (ins.floorLabel != null) 'Floor ${ins.floorLabel}',
                      ins.status,
                    ].join(' · '),
                  ),
                  const SizedBox(height: KSpacing.s16),
                  if (ins.inspectionType == 'reinspection') ...[
                    Container(
                      padding: const EdgeInsets.all(KSpacing.s12),
                      decoration: BoxDecoration(
                        color: colors.infoTint,
                        borderRadius: KRadii.smAll,
                        border: Border.all(color: colors.infoText),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Reinspection',
                            style: context.kType.label
                                .copyWith(color: colors.infoText),
                          ),
                          const SizedBox(height: KSpacing.s4),
                          Text(
                            ins.defectIds.isEmpty
                                ? 'Linked to parent inspection ${ins.parentInspectionId ?? ''}.'
                                : 'Pre-filled with ${ins.defectIds.length} open defect(s) to re-check.',
                            style: context.kType.body
                                .copyWith(color: colors.textPrimary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: KSpacing.s16),
                  ],
                  if (ins.returnedReason != null &&
                      ins.returnedReason!.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(KSpacing.s12),
                      decoration: BoxDecoration(
                        color: colors.dangerText.withValues(alpha: 0.1),
                        borderRadius: KRadii.smAll,
                      ),
                      child: Text(
                        'Returned: ${ins.returnedReason}',
                        style: context.kType.body
                            .copyWith(color: colors.dangerText),
                      ),
                    ),
                    const SizedBox(height: KSpacing.s16),
                  ],
                  KProgressRuler(
                    current: answered,
                    total: total == 0 ? 1 : total,
                    summaryLabel: '$answered / $total answered',
                    semanticsLabel: 'Inspection progress',
                  ),
                  const SizedBox(height: KSpacing.s24),
                  if (controller.canPerform(ins) &&
                      (ins.status == 'scheduled' ||
                          ins.status == 'in_progress' ||
                          ins.status == 'returned'))
                    KButton(
                      label: ins.status == 'scheduled'
                          ? 'Start inspection'
                          : 'Continue checklist',
                      isLoading: controller.isSubmitting.value,
                      onPressed: ins.status == 'in_progress'
                          ? () => Get.toNamed<void>(
                                '/field/inspections/${ins.id}/checklist',
                              )
                          : controller.startOrResume,
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class FieldChecklistPage extends GetView<FieldInspectionController> {
  const FieldChecklistPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final localeCode = Localizations.localeOf(context).languageCode;

    return KEffectListener(
      bus: controller.effects,
      messageMapper: (k) => FailureMessages.messageForContext(context, k),
      failureMapper: (f) => FailureMessages.forContext(context, f),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          title: const Text('Checklist'),
          actions: [
            KButton(
              label: 'Review',
              variant: KButtonVariant.tertiary,
              isCompact: true,
              onPressed: () => Get.toNamed<void>(
                '/field/inspections/${controller.inspectionId}/review',
              ),
            ),
          ],
        ),
        body: Obx(() {
          final tv = controller.template.value;
          if (tv == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final cats = tv.categories;
          final catIdx =
              controller.selectedCategoryIndex.value.clamp(0, cats.length - 1);
          final cat = cats[catIdx];
          final items = controller.visibleItems(cat);
          final total = controller.totalVisibleItems;
          final answered = controller.answeredCount;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  KSpacing.s16,
                  KSpacing.s12,
                  KSpacing.s16,
                  KSpacing.s8,
                ),
                child: KProgressRuler(
                  current: answered,
                  total: total == 0 ? 1 : total,
                  summaryLabel: '$answered / $total answered',
                  semanticsLabel: 'Checklist progress',
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: KSpacing.s16),
                  itemCount: cats.length,
                  separatorBuilder: (_, _) => const SizedBox(width: KSpacing.s8),
                  itemBuilder: (_, i) => ChoiceChip(
                    label: Text(cats[i].name),
                    selected: i == catIdx,
                    onSelected: (_) =>
                        controller.selectedCategoryIndex.value = i,
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(KSpacing.s16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final rawAns = controller.answers[item.id];
                    final selected = switch (rawAns) {
                      'pass' => ChecklistAnswer.pass,
                      'fail' => ChecklistAnswer.fail,
                      'na' => ChecklistAnswer.na,
                      _ => null,
                    };

                    return Padding(
                      padding: const EdgeInsets.only(bottom: KSpacing.s12),
                      child: KSection(
                        title: cat.name,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(KSpacing.s16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.label,
                                  style: type.bodyLarge
                                      .copyWith(color: colors.textPrimary),
                                ),
                                const SizedBox(height: KSpacing.s12),
                                KAnswerControl(
                                  selected: selected,
                                  onChanged: (ans) =>
                                      controller.setAnswer(item, ans),
                                ),
                                if (selected == ChecklistAnswer.fail) ...[
                                  const SizedBox(height: KSpacing.s12),
                                  KButton(
                                    label: 'Report defect',
                                    icon: LucideIcons.alertTriangle,
                                    variant: KButtonVariant.secondary,
                                    isCompact: true,
                                    onPressed: () => Get.toNamed<void>(
                                      '/field/defects/new?inspectionId=${controller.inspectionId}&itemId=${item.id}',
                                      arguments: {
                                        'title': item.label,
                                        'category': item.defaultDefectCategory,
                                      },
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class FieldInspectionReviewPage extends GetView<FieldInspectionController> {
  const FieldInspectionReviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final localeCode = Localizations.localeOf(context).languageCode;

    return KEffectListener(
      bus: controller.effects,
      messageMapper: (k) => FailureMessages.messageForContext(context, k),
      failureMapper: (f) => FailureMessages.forContext(context, f),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(title: const Text('Review & submit')),
        body: Obx(() {
          final missing = controller.missingRequiredItems;
          final total = controller.totalVisibleItems;
          final answered = controller.answeredCount;

          return ListView(
            padding: const EdgeInsets.all(KSpacing.s16),
            children: [
              KProgressRuler(
                current: controller.submittedMoment.value
                    ? (total == 0 ? 1 : total)
                    : answered,
                total: total == 0 ? 1 : total,
                summaryLabel: controller.submittedMoment.value
                    ? 'Submitted'
                    : '$answered / $total answered',
                semanticsLabel: 'Inspection submission progress',
              ),
              if (controller.submittedMoment.value) ...[
                const SizedBox(height: KSpacing.s16),
                Container(
                  padding: const EdgeInsets.all(KSpacing.s16),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: KRadii.mdAll,
                    border: Border.all(color: colors.successText),
                  ),
                  child: Row(
                    children: [
                      Icon(LucideIcons.checkCircle2, color: colors.successText),
                      const SizedBox(width: KSpacing.s12),
                      Expanded(
                        child: Text(
                          'Inspection submitted',
                          style: type.h3.copyWith(color: colors.successText),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: KSpacing.s16),
              if (missing.isNotEmpty) ...[
                KSection(
                  title: 'Missing required items (${missing.length})',
                  children: [
                    for (final m in missing) KListRow(title: m.label),
                  ],
                ),
                const SizedBox(height: KSpacing.s16),
              ],
              if (!controller.submittedMoment.value)
                KButton(
                  label: 'Submit inspection',
                  isLoading: controller.isSubmitting.value,
                  disabledReason: missing.isNotEmpty
                      ? 'Answer all required items first'
                      : null,
                  onPressed:
                      missing.isEmpty ? controller.submitInspection : null,
                ),
            ],
          );
        }),
      ),
    );
  }
}
