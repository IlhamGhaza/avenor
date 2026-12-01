import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/admin/admin_routes.dart';
import '../../../../core/domain/enums.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/domain/ui_effect.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/security/permission_service.dart';
import '../../../../core/utils/id_gen.dart';
import '../../../../design_system/components/empty_state.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_effect_listener.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_state_view.dart';
import '../../../../design_system/components/k_text_field.dart';
import '../../../../design_system/components/severity_badge.dart';
import '../../../../design_system/components/status_chip.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../defects/domain/entities/defect_models.dart';
import '../../../defects/domain/repositories/defect_repository.dart';
import '../../../inspections/domain/entities/inspection_models.dart';
import '../../../inspections/domain/repositories/inspection_repository.dart';
import '../../../members/domain/entities/member_models.dart';
import '../../../members/domain/repositories/member_repository.dart';
import '../../../projects/domain/entities/project_models.dart';
import '../../../projects/domain/repositories/project_repository.dart';
import '../../../templates/domain/entities/template_models.dart';
import '../../../templates/domain/repositories/template_repository.dart';

class AdminWorkController extends GetxController {
  AdminWorkController(this._inspections, this._defects);

  final InspectionRepository _inspections;
  final DefectRepository _defects;

  final segment = 0.obs; // 0: Inspections, 1: Defects, 2: Reviews
  final inspectionsState = Rx<ViewState<List<Inspection>>>(const Loading());
  final defectsState = Rx<ViewState<List<Defect>>>(const Loading());
  final selectedDefectIds = <String>{}.obs;
  final effects = UiEffectBus();

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> loadAll() async {
    inspectionsState.value = const Loading();
    defectsState.value = const Loading();

    final iRes = await _inspections.listInspections();
    inspectionsState.value = switch (iRes) {
      Ok(:final value) => value.isEmpty ? const Empty() : Success(value),
      Err(:final failure) => Failure(failure),
    };

    final dRes = await _defects.listDefects();
    defectsState.value = switch (dRes) {
      Ok(:final value) => value.isEmpty ? const Empty() : Success(value),
      Err(:final failure) => Failure(failure),
    };
  }

  void toggleDefectSelected(String id) {
    if (selectedDefectIds.contains(id)) {
      selectedDefectIds.remove(id);
    } else {
      selectedDefectIds.add(id);
    }
  }

  @override
  void onClose() {
    effects.dispose();
    super.onClose();
  }
}

class AdminWorkView extends GetView<AdminWorkController> {
  const AdminWorkView({super.key});

  @override
  Widget build(BuildContext context) {
    final perms = Get.find<PermissionService>();
    final colors = context.kColors;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(KSpacing.s16),
          child: Row(
            children: [
              Expanded(
                child: Obx(
                  () => SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(value: 0, label: Text('Inspections')),
                      ButtonSegment(value: 1, label: Text('Defects')),
                      ButtonSegment(value: 2, label: Text('Reviews')),
                    ],
                    selected: {controller.segment.value},
                    onSelectionChanged: (s) => controller.segment.value = s.first,
                  ),
                ),
              ),
              const SizedBox(width: KSpacing.s8),
              if (perms.can('inspection.schedule'))
                KButton(
                  label: 'Schedule',
                  icon: LucideIcons.calendarPlus,
                  isCompact: true,
                  onPressed: () =>
                      Get.toNamed<void>(AdminRoutes.inspectionSchedule),
                ),
            ],
          ),
        ),
        Expanded(
          child: Obx(() {
            final seg = controller.segment.value;
            if (seg == 1) {
              return _DefectsList(controller: controller);
            }
            return RefreshIndicator(
              onRefresh: controller.loadAll,
              child: KStateView<List<Inspection>>(
                state: controller.inspectionsState.value,
                onRetry: controller.loadAll,
                emptyBuilder: (_) => const EmptyState(
                  icon: LucideIcons.clipboardList,
                  headline: 'No inspections',
                  message: 'Schedule inspections for units to begin.',
                ),
                builder: (context, items) {
                  final filtered = seg == 2
                      ? items.where((i) => i.status == 'submitted').toList()
                      : items;
                  if (filtered.isEmpty) {
                    return const EmptyState(
                      icon: LucideIcons.badgeCheck,
                      headline: 'No inspections awaiting review',
                      message: 'Submitted inspections will appear here.',
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.all(KSpacing.s16),
                    children: [
                      KSection(
                        title: seg == 2 ? 'Awaiting review' : 'Inspections',
                        children: [
                          for (final ins in filtered)
                            KListRow(
                              title: ins.unitCode ?? ins.unitId,
                              supporting:
                                  '${ins.scheduledFor ?? ''} · ${ins.inspectorName ?? ''}',
                              trailing: StatusChip(
                                label: ins.status,
                                icon: LucideIcons.circleDot,
                                tone: ins.status == 'approved'
                                    ? KStatusTone.success
                                    : ins.status == 'submitted'
                                        ? KStatusTone.warning
                                        : KStatusTone.info,
                              ),
                              onTap: () => Get.toNamed<void>(
                                '/admin/inspections/${ins.id}',
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _DefectsList extends StatelessWidget {
  const _DefectsList({required this.controller});
  final AdminWorkController controller;

  @override
  Widget build(BuildContext context) {
    final perms = Get.find<PermissionService>();
    return Column(
      children: [
        if (controller.selectedDefectIds.isNotEmpty && perms.can('defect.assign'))
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: KSpacing.s16),
            child: KButton(
              label: 'Assign ${controller.selectedDefectIds.length} defects',
              fullWidth: true,
              onPressed: () => Get.toNamed<void>(
                AdminRoutes.defectsAssign,
                arguments: controller.selectedDefectIds.toList(),
              ),
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: controller.loadAll,
            child: KStateView<List<Defect>>(
              state: controller.defectsState.value,
              onRetry: controller.loadAll,
              emptyBuilder: (_) => const EmptyState(
                icon: LucideIcons.checkCircle2,
                headline: 'No defects',
                message: 'Reported defects will appear here.',
              ),
              builder: (context, items) => ListView(
                padding: const EdgeInsets.all(KSpacing.s16),
                children: [
                  KSection(
                    title: 'Defects',
                    children: [
                      for (final d in items)
                        KListRow(
                          title: d.title,
                          supporting:
                              '${d.code ?? ''} · ${d.unitCode ?? d.unitId} · ${d.status}',
                          leading: Checkbox(
                            value: controller.selectedDefectIds.contains(d.id),
                            onChanged: (_) =>
                                controller.toggleDefectSelected(d.id),
                          ),
                          trailing: SeverityBadge(
                            severity: _parseSeverity(d.severity),
                            label: d.severity,
                          ),
                          onTap: () =>
                              Get.toNamed<void>('/admin/defects/${d.id}'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  DefectSeverity _parseSeverity(String s) => switch (s) {
        'critical' => DefectSeverity.critical,
        'major' => DefectSeverity.major,
        'cosmetic' => DefectSeverity.cosmetic,
        _ => DefectSeverity.minor,
      };
}

class AdminScheduleInspectionsController extends GetxController {
  AdminScheduleInspectionsController(
    this._projects,
    this._templates,
    this._members,
    this._inspections,
  );

  final ProjectRepository _projects;
  final TemplateRepository _templates;
  final MemberRepository _members;
  final InspectionRepository _inspections;

  final projects = <Project>[].obs;
  final selectedProjectId = RxnString();
  final units = <PropertyUnit>[].obs;
  final selectedUnitIds = <String>{}.obs;
  final templates = <InspectionTemplate>[].obs;
  final selectedTemplateVersionId = RxnString();
  final inspectors = <ProjectMember>[].obs;
  final selectedInspectorId = RxnString();
  final scheduledDate = DateTime.now().add(const Duration(days: 1)).obs;
  final isSubmitting = false.obs;
  final effects = UiEffectBus();

  @override
  void onInit() {
    super.onInit();
    _init();
  }

  Future<void> _init() async {
    final pRes = await _projects.listProjects();
    if (pRes case Ok(:final value)) {
      projects.assignAll(value);
      if (value.isNotEmpty) {
        await selectProject(value.first.id);
      }
    }
    final tRes = await _templates.listTemplates();
    if (tRes case Ok(:final value)) {
      templates.assignAll(
        value.where((t) => t.latestVersionId != null).toList(),
      );
      selectedTemplateVersionId.value = templates.firstOrNull?.latestVersionId;
    }
  }

  Future<void> selectProject(String projectId) async {
    selectedProjectId.value = projectId;
    final uRes = await _projects.listUnits(projectId);
    if (uRes case Ok(:final value)) units.assignAll(value);

    final mRes = await _members.listProjectMembers(projectId);
    if (mRes case Ok(:final value)) {
      inspectors.assignAll(
        value.where((m) => m.projectRole == 'inspector').toList(),
      );
      selectedInspectorId.value = inspectors.firstOrNull?.userId;
    }
  }

  Future<void> submit() async {
    final tvId = selectedTemplateVersionId.value;
    final insId = selectedInspectorId.value;
    if (tvId == null || insId == null || selectedUnitIds.isEmpty) return;
    if (isSubmitting.value) return;

    isSubmitting.value = true;
    final dateStr = scheduledDate.value.toIso8601String().substring(0, 10);
    final items = [
      for (final uid in selectedUnitIds)
        {
          'id': IdGen.v7(),
          'unit_id': uid,
          'template_version_id': tvId,
          'inspector_id': insId,
          'inspection_type': 'initial',
          'scheduled_for': dateStr,
        },
    ];
    final res = await _inspections.bulkScheduleInspections(items);
    isSubmitting.value = false;
    switch (res) {
      case Ok():
        effects.emit(const ShowMessage(MessageKey.savedOnPhone));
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

class AdminScheduleInspectionsPage
    extends GetView<AdminScheduleInspectionsController> {
  const AdminScheduleInspectionsPage({super.key});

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
        appBar: AppBar(title: const Text('Schedule inspections')),
        body: ListView(
          padding: const EdgeInsets.all(KSpacing.s16),
          children: [
            Obx(
              () => DropdownButtonFormField<String>(
                initialValue: controller.selectedProjectId.value,
                decoration: const InputDecoration(labelText: 'Project'),
                items: [
                  for (final p in controller.projects)
                    DropdownMenuItem(value: p.id, child: Text(p.name)),
                ],
                onChanged: (v) {
                  if (v != null) controller.selectProject(v);
                },
              ),
            ),
            const SizedBox(height: KSpacing.s12),
            Obx(
              () => DropdownButtonFormField<String>(
                initialValue: controller.selectedTemplateVersionId.value,
                decoration: const InputDecoration(labelText: 'Template version'),
                items: [
                  for (final t in controller.templates)
                    DropdownMenuItem(
                      value: t.latestVersionId,
                      child: Text('${t.name} (v${t.latestVersionNumber})'),
                    ),
                ],
                onChanged: (v) =>
                    controller.selectedTemplateVersionId.value = v,
              ),
            ),
            const SizedBox(height: KSpacing.s12),
            Obx(
              () => DropdownButtonFormField<String>(
                initialValue: controller.selectedInspectorId.value,
                decoration: const InputDecoration(labelText: 'Inspector'),
                items: [
                  for (final m in controller.inspectors)
                    DropdownMenuItem(
                      value: m.userId,
                      child: Text(m.displayName),
                    ),
                ],
                onChanged: (v) => controller.selectedInspectorId.value = v,
              ),
            ),
            const SizedBox(height: KSpacing.s16),
            Obx(
              () => KSection(
                title: 'Units (${controller.selectedUnitIds.length} selected)',
                children: [
                  for (final u in controller.units)
                    CheckboxListTile(
                      title: Text(u.code),
                      value: controller.selectedUnitIds.contains(u.id),
                      onChanged: (checked) {
                        if (checked == true) {
                          controller.selectedUnitIds.add(u.id);
                        } else {
                          controller.selectedUnitIds.remove(u.id);
                        }
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: KSpacing.s24),
            Obx(
              () => KButton(
                label:
                    'Schedule ${controller.selectedUnitIds.length} inspections',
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

class AdminInspectionReviewController extends GetxController {
  AdminInspectionReviewController(this._repo, this.inspectionId);
  final InspectionRepository _repo;
  final String inspectionId;

  final state = Rx<ViewState<Inspection>>(const Loading());
  final isSubmitting = false.obs;
  final effects = UiEffectBus();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    state.value = const Loading();
    final res = await _repo.getInspection(inspectionId);
    state.value = switch (res) {
      Ok(:final value) => Success(value),
      Err(:final failure) => Failure(failure),
    };
  }

  Future<void> approve() async {
    final cur = switch (state.value) {
      Success(:final data) => data,
      _ => null,
    };
    if (cur == null || isSubmitting.value) return;
    isSubmitting.value = true;
    final res = await _repo.transitionInspection(
      inspectionId: inspectionId,
      action: 'approve',
      expectedStatus: cur.status,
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

  Future<void> returnInspection(String reason) async {
    final cur = switch (state.value) {
      Success(:final data) => data,
      _ => null,
    };
    if (cur == null || isSubmitting.value) return;
    isSubmitting.value = true;
    final res = await _repo.transitionInspection(
      inspectionId: inspectionId,
      action: 'return',
      expectedStatus: cur.status,
      reason: reason,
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

class AdminInspectionReviewPage
    extends GetView<AdminInspectionReviewController> {
  const AdminInspectionReviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final perms = Get.find<PermissionService>();
    final localeCode = Localizations.localeOf(context).languageCode;

    return KEffectListener(
      bus: controller.effects,
      messageMapper: (k) => FailureMessages.messageForContext(context, k),
      failureMapper: (f) => FailureMessages.forContext(context, f),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(title: const Text('Review inspection')),
        body: Obx(
          () => KStateView<Inspection>(
            state: controller.state.value,
            onRetry: controller.load,
            builder: (context, ins) => ListView(
              padding: const EdgeInsets.all(KSpacing.s16),
              children: [
                KSection(
                  title: ins.unitCode ?? ins.unitId,
                  children: [
                    KListRow(
                      title: 'Status: ${ins.status}',
                      supporting:
                          'Responses: ${ins.responses.length} · Defects: ${ins.defectIds.length}',
                    ),
                  ],
                ),
                if (ins.status == 'submitted' &&
                    perms.can('inspection.review', ins.projectId)) ...[
                  const SizedBox(height: KSpacing.s24),
                  Row(
                    children: [
                      Expanded(
                        child: KButton(
                          label: 'Return',
                          variant: KButtonVariant.secondary,
                          isLoading: controller.isSubmitting.value,
                          onPressed: () => _showReturnDialog(context),
                        ),
                      ),
                      const SizedBox(width: KSpacing.s12),
                      Expanded(
                        child: KButton(
                          label: 'Approve inspection',
                          isLoading: controller.isSubmitting.value,
                          onPressed: controller.approve,
                        ),
                      ),
                    ],
                  ),
                ],
                if (ins.status == 'approved' || ins.status == 'returned') ...[
                  const SizedBox(height: KSpacing.s16),
                  KButton(
                    label: 'Schedule reinspection',
                    icon: LucideIcons.rotateCcw,
                    variant: KButtonVariant.secondary,
                    isLoading: controller.isSubmitting.value,
                    onPressed: () async {
                      final tomorrow = DateTime.now()
                          .add(const Duration(days: 1))
                          .toIso8601String()
                          .substring(0, 10);
                      await Get.find<InspectionRepository>().scheduleInspection(
                        id: IdGen.v7(),
                        unitId: ins.unitId,
                        templateVersionId: ins.templateVersionId,
                        inspectorId: ins.inspectorId ?? '',
                        scheduledFor: tomorrow,
                        inspectionType: 'reinspection',
                        parentInspectionId: ins.id,
                      );
                      controller.effects
                          .emit(const ShowMessage(MessageKey.savedOnPhone));
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showReturnDialog(BuildContext context) async {
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Return inspection'),
        content: KTextField(label: 'Reason', controller: ctrl),
        actions: [
          KButton(
            label: 'Cancel',
            variant: KButtonVariant.tertiary,
            isCompact: true,
            onPressed: () => Navigator.pop(ctx),
          ),
          KButton(
            label: 'Return inspection',
            variant: KButtonVariant.destructive,
            isCompact: true,
            onPressed: () {
              if (ctrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              controller.returnInspection(ctrl.text.trim());
            },
          ),
        ],
      ),
    );
  }
}

class AdminBulkAssignController extends GetxController {
  AdminBulkAssignController(this._members, this._defects, this.defectIds);
  final MemberRepository _members;
  final DefectRepository _defects;
  final List<String> defectIds;

  final companies = <ContractorCompany>[].obs;
  final selectedCompanyId = RxnString();
  final isSubmitting = false.obs;
  final effects = UiEffectBus();

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    final res = await _members.listContractorCompanies();
    if (res case Ok(:final value)) {
      companies.assignAll(value);
      selectedCompanyId.value = value.firstOrNull?.id;
    }
  }

  Future<void> assign() async {
    final cid = selectedCompanyId.value;
    if (cid == null || isSubmitting.value) return;
    isSubmitting.value = true;
    final res = await _defects.bulkAssign(
      defectIds: defectIds,
      contractorCompanyId: cid,
    );
    isSubmitting.value = false;
    switch (res) {
      case Ok():
        effects.emit(const ShowMessage(MessageKey.savedOnPhone));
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

class AdminBulkAssignPage extends GetView<AdminBulkAssignController> {
  const AdminBulkAssignPage({super.key});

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
        appBar: AppBar(title: const Text('Assign defects')),
        body: ListView(
          padding: const EdgeInsets.all(KSpacing.s16),
          children: [
            Text('Selected defects: ${controller.defectIds.length}'),
            const SizedBox(height: KSpacing.s16),
            Obx(
              () => DropdownButtonFormField<String>(
                initialValue: controller.selectedCompanyId.value,
                decoration:
                    const InputDecoration(labelText: 'Contractor company'),
                items: [
                  for (final c in controller.companies)
                    DropdownMenuItem(value: c.id, child: Text(c.name)),
                ],
                onChanged: (v) => controller.selectedCompanyId.value = v,
              ),
            ),
            const SizedBox(height: KSpacing.s24),
            Obx(
              () => KButton(
                label: 'Assign ${controller.defectIds.length} defects',
                isLoading: controller.isSubmitting.value,
                onPressed: controller.assign,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
