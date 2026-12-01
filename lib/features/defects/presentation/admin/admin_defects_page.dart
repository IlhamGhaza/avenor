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
import '../../../../design_system/components/empty_state.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_effect_listener.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_state_view.dart';
import '../../../../design_system/components/k_text_field.dart';
import '../../../../design_system/components/k_title_block.dart';
import '../../../../design_system/components/severity_badge.dart';
import '../../../../design_system/components/status_chip.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../domain/entities/defect_models.dart';
import '../../domain/repositories/defect_repository.dart';
import '../../domain/state_machine/defect_state_machine.dart';

class AdminDefectsController extends GetxController {
  AdminDefectsController(
    this._repo, {
    String? initialProjectId,
    String? initialSeverity,
    String? initialStatus,
    String? initialAssigneeCompanyId,
    bool initialOverdue = false,
  })  : projectIdFilter = RxnString(initialProjectId),
        severityFilter = RxnString(initialSeverity),
        statusFilter = RxnString(initialStatus),
        assigneeCompanyIdFilter = RxnString(initialAssigneeCompanyId),
        overdueOnly = initialOverdue.obs;

  final DefectRepository _repo;

  final state = Rx<ViewState<List<Defect>>>(const Loading());
  final RxnString projectIdFilter;
  final RxnString severityFilter;
  final RxnString statusFilter;
  final RxnString assigneeCompanyIdFilter;
  final RxBool overdueOnly;
  final searchQuery = ''.obs;
  final selectedIds = <String>{}.obs;

  bool get hasActiveFilters =>
      severityFilter.value != null ||
      statusFilter.value != null ||
      assigneeCompanyIdFilter.value != null ||
      overdueOnly.value ||
      searchQuery.value.isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  void clearFilters() {
    severityFilter.value = null;
    statusFilter.value = null;
    assigneeCompanyIdFilter.value = null;
    overdueOnly.value = false;
    searchQuery.value = '';
    load();
  }

  Future<void> load() async {
    state.value = const Loading();
    final res = await _repo.listDefects(
      projectId: projectIdFilter.value,
      severity: severityFilter.value,
      status: statusFilter.value,
      assigneeCompanyId: assigneeCompanyIdFilter.value,
      overdue: overdueOnly.value ? true : null,
      query: searchQuery.value.trim().isEmpty ? null : searchQuery.value.trim(),
    );
    state.value = switch (res) {
      Ok(:final value) => value.isEmpty ? const Empty() : Success(value),
      Err(:final failure) => Failure(failure),
    };
  }
}

class AdminDefectsPage extends GetView<AdminDefectsController> {
  const AdminDefectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final perms = Get.find<PermissionService>();
    final isId = Localizations.localeOf(context).languageCode == 'id';

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: Text(isId ? 'Temuan' : 'Defects')),
      body: Obx(
        () => KStateView<List<Defect>>(
          state: controller.state.value,
          onRetry: controller.load,
          emptyBuilder: (_) => ListView(
            padding: const EdgeInsets.all(KSpacing.s16),
            children: [
              _DefectsFilterBar(isId: isId),
              const SizedBox(height: KSpacing.s16),
              EmptyState(
                icon: LucideIcons.checkCircle2,
                headline:
                    isId ? 'Tidak ada temuan cocok' : 'No matching defects',
                message: isId
                    ? 'Ubah filter atau tunggu inspektor melaporkan temuan.'
                    : 'Adjust filters or wait for inspectors to report findings.',
              ),
            ],
          ),
          builder: (context, items) => ListView(
            padding: const EdgeInsets.all(KSpacing.s16),
            children: [
              _DefectsFilterBar(isId: isId),
              if (controller.selectedIds.isNotEmpty &&
                  perms.can('defect.assign')) ...[
                const SizedBox(height: KSpacing.s12),
                KButton(
                  label: 'Assign ${controller.selectedIds.length} defects',
                  fullWidth: true,
                  onPressed: () => Get.toNamed<void>(
                    AdminRoutes.defectsAssign,
                    arguments: controller.selectedIds.toList(),
                  ),
                ),
              ],
              const SizedBox(height: KSpacing.s16),
              KSection(
                title: '${isId ? 'Temuan' : 'Defects'} (${items.length})',
                children: [
                  for (final d in items)
                    KListRow(
                      key: ValueKey('defect_${d.id}'),
                      title: d.title,
                      supporting:
                          '${d.code ?? ''} · ${d.unitCode ?? d.unitId} · ${d.status}${d.escalationLevel > 0 ? ' · L${d.escalationLevel}' : ''}',
                      leading: Checkbox(
                        value: controller.selectedIds.contains(d.id),
                        onChanged: (v) {
                          if (v == true) {
                            controller.selectedIds.add(d.id);
                          } else {
                            controller.selectedIds.remove(d.id);
                          }
                        },
                      ),
                      trailing: Wrap(
                        spacing: KSpacing.s4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (d.escalationLevel > 0)
                            StatusChip(
                              label: 'L${d.escalationLevel}',
                              icon: LucideIcons.alertTriangle,
                              tone: KStatusTone.danger,
                            ),
                          SeverityBadge(
                            severity: switch (d.severity) {
                              'critical' => DefectSeverity.critical,
                              'major' => DefectSeverity.major,
                              'cosmetic' => DefectSeverity.cosmetic,
                              _ => DefectSeverity.minor,
                            },
                            label: d.severity,
                          ),
                        ],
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
    );
  }
}

class _DefectsFilterBar extends GetView<AdminDefectsController> {
  const _DefectsFilterBar({required this.isId});

  final bool isId;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          decoration: InputDecoration(
            hintText: isId
                ? 'Cari kode atau judul temuan'
                : 'Search defect code or title',
            prefixIcon: const Icon(LucideIcons.search, size: 18),
          ),
          onSubmitted: (v) {
            controller.searchQuery.value = v;
            controller.load();
          },
        ),
        const SizedBox(height: KSpacing.s8),
        Obx(
          () => Wrap(
            spacing: KSpacing.s8,
            runSpacing: KSpacing.s8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilterChip(
                label: Text(isId ? 'Terlambat' : 'Overdue'),
                selected: controller.overdueOnly.value,
                onSelected: (v) {
                  controller.overdueOnly.value = v;
                  controller.load();
                },
              ),
              for (final sev in const [
                'critical',
                'major',
                'minor',
                'cosmetic',
              ])
                FilterChip(
                  label: Text(sev),
                  selected: controller.severityFilter.value == sev,
                  onSelected: (v) {
                    controller.severityFilter.value = v ? sev : null;
                    controller.load();
                  },
                ),
              for (final st in const [
                'reported',
                'assigned',
                'in_progress',
                'ready_for_verification',
                'rejected',
                'closed',
              ])
                FilterChip(
                  label: Text(st.replaceAll('_', ' ')),
                  selected: controller.statusFilter.value == st,
                  onSelected: (v) {
                    controller.statusFilter.value = v ? st : null;
                    controller.load();
                  },
                ),
              if (controller.hasActiveFilters)
                KButton(
                  label: isId ? 'Reset' : 'Clear',
                  variant: KButtonVariant.tertiary,
                  isCompact: true,
                  onPressed: controller.clearFilters,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class AdminDefectDetailController extends GetxController {
  AdminDefectDetailController(this._repo, this._perms, this.defectId);

  final DefectRepository _repo;
  final PermissionService _perms;
  final String defectId;

  final state = Rx<ViewState<Defect>>(const Loading());
  final events = <DefectEvent>[].obs;
  final isSubmitting = false.obs;
  final effects = UiEffectBus();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    state.value = const Loading();
    final res = await _repo.getDefect(defectId);
    final evRes = await _repo.getEvents(defectId);
    if (evRes case Ok(:final value)) events.assignAll(value);
    state.value = switch (res) {
      Ok(:final value) => Success(value),
      Err(:final failure) => Failure(failure),
    };
  }

  List<DefectAction> allowedActions(Defect d) =>
      DefectStateMachine.allowedActions(
        d,
        canAssign: _perms.can('defect.assign', d.projectId),
        canRepair: false,
        canVerify: false,
        canClose: _perms.can('defect.close', d.projectId),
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
    final res = await _repo.transitionDefect(
      defectId: defectId,
      action: action,
      expectedStatus: d.status,
      payload: {
        if (reason != null && reason.isNotEmpty) 'reason': reason,
      },
    );
    isSubmitting.value = false;
    switch (res) {
      case Ok(:final value):
        state.value = Success(value);
        effects.emit(const ShowMessage(MessageKey.savedOnPhone));
        await load();
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  Future<void> toggleOwnerVisibility(bool visible) async {
    final d = switch (state.value) {
      Success(:final data) => data,
      _ => null,
    };
    if (d == null) return;
    final res = await _repo.updateDefectFields(
      defectId: defectId,
      expectedVersion: d.version,
      ownerVisible: visible,
    );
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

class AdminDefectDetailPage extends GetView<AdminDefectDetailController> {
  const AdminDefectDetailPage({super.key});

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
        appBar: AppBar(title: const Text('Defect')),
        body: Obx(
          () => KStateView<Defect>(
            state: controller.state.value,
            onRetry: controller.load,
            builder: (context, d) {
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
                  const SizedBox(height: KSpacing.s16),
                  KSection(
                    title: 'Details',
                    children: [
                      KListRow(title: d.title, supporting: d.description),
                      if (d.escalationLevel > 0)
                        KListRow(
                          title: localeCode == 'id'
                              ? 'Eskalasi SLA'
                              : 'SLA escalation',
                          supporting: localeCode == 'id'
                              ? 'Level ${d.escalationLevel} — melewati batas waktu SLA'
                              : 'Level ${d.escalationLevel} — overdue escalation active',
                          trailing: StatusChip(
                            label: 'L${d.escalationLevel}',
                            icon: LucideIcons.alertTriangle,
                            tone: KStatusTone.danger,
                          ),
                        ),
                      if (d.deadlineAt != null && d.deadlineAt!.isNotEmpty)
                        KListRow(
                          title: localeCode == 'id'
                              ? 'Batas waktu SLA'
                              : 'SLA deadline',
                          supporting: d.deadlineAt,
                        ),
                      if (perms.can('defect.owner_visibility', d.projectId))
                        SwitchListTile(
                          title: const Text('Visible to unit owner'),
                          value: d.ownerVisible,
                          onChanged: controller.toggleOwnerVisibility,
                        ),
                    ],
                  ),
                  const SizedBox(height: KSpacing.s16),
                  Wrap(
                    spacing: KSpacing.s8,
                    runSpacing: KSpacing.s8,
                    children: [
                      if (actions.contains(DefectAction.assign))
                        KButton(
                          label: 'Assign',
                          isCompact: true,
                          onPressed: () => Get.toNamed<void>(
                            AdminRoutes.defectsAssign,
                            arguments: [d.id],
                          ),
                        ),
                      if (actions.contains(DefectAction.close))
                        KButton(
                          label: 'Close defect',
                          isCompact: true,
                          onPressed: () => controller.transition('close'),
                        ),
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
                  const SizedBox(height: KSpacing.s16),
                  if (controller.events.isNotEmpty)
                    KSection(
                      title: 'History',
                      children: [
                        for (final e in controller.events)
                          KListRow(
                            title: e.action,
                            supporting:
                                '${e.actorName ?? ''} · ${e.createdAt}${e.reason != null ? ' · ${e.reason}' : ''}',
                          ),
                      ],
                    ),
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
