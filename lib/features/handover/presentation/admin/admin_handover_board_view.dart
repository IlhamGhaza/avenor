import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/admin/admin_routes.dart';
import '../../../../core/domain/enums.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../design_system/components/empty_state.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_progress_ruler.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_state_view.dart';
import '../../../../design_system/components/status_chip.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';
import '../../../projects/domain/entities/project_models.dart';
import '../../../projects/domain/repositories/project_repository.dart';

/// Controller for `A-HND-01` Handover Board (`M3-01`).
class AdminHandoverBoardController extends GetxController {
  AdminHandoverBoardController(this._projects);

  final ProjectRepository _projects;

  final projects = <Project>[].obs;
  final selectedProjectId = RxnString();
  final unitsState = Rx<ViewState<List<PropertyUnit>>>(const Loading());
  final filterGroup = 'all'.obs;

  @override
  void onInit() {
    super.onInit();
    loadProjects();
  }

  Future<void> loadProjects() async {
    unitsState.value = const Loading();
    final res = await _projects.listProjects();
    switch (res) {
      case Ok(:final value):
        projects.assignAll(value);
        if (value.isEmpty) {
          unitsState.value = const Empty();
          return;
        }
        selectedProjectId.value ??= value.first.id;
        await loadUnits();
      case Err(:final failure):
        unitsState.value = Failure(failure);
    }
  }

  Future<void> selectProject(String projectId) async {
    selectedProjectId.value = projectId;
    await loadUnits();
  }

  Future<void> loadUnits() async {
    final pid = selectedProjectId.value;
    if (pid == null) {
      unitsState.value = const Empty();
      return;
    }
    unitsState.value = const Loading();
    final res = await _projects.listUnits(pid);
    unitsState.value = switch (res) {
      Ok(:final value) => value.isEmpty ? const Empty() : Success(value),
      Err(:final failure) => Failure(failure),
    };
  }
}

/// `A-HND-01` Handover board grouping units by handover readiness/status (`M3-01`).
class AdminHandoverBoardView extends GetView<AdminHandoverBoardController> {
  const AdminHandoverBoardView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final isId = Localizations.localeOf(context).languageCode == 'id';

    return Obx(() {
      final projectList = controller.projects;
      final selectedPid = controller.selectedProjectId.value;

      return Column(
        children: [
          if (projectList.length > 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                KSpacing.s16,
                KSpacing.s12,
                KSpacing.s16,
                0,
              ),
              child: DropdownButtonFormField<String>(
                initialValue: selectedPid,
                decoration: InputDecoration(
                  labelText: isId ? 'Proyek' : 'Project',
                ),
                items: [
                  for (final p in projectList)
                    DropdownMenuItem(value: p.id, child: Text('${p.code} · ${p.name}')),
                ],
                onChanged: (v) {
                  if (v != null) controller.selectProject(v);
                },
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.loadUnits,
              child: KStateView<List<PropertyUnit>>(
                state: controller.unitsState.value,
                onRetry: controller.loadUnits,
                emptyBuilder: (_) => EmptyState(
                  icon: LucideIcons.keyRound,
                  headline: isId ? 'Belum ada unit' : 'No units yet',
                  message: isId
                      ? 'Buat unit di proyek untuk memulai proses serah terima.'
                      : 'Add units to a project to start preparing digital handovers.',
                ),
                builder: (context, units) {
                  final ready = units
                      .where((u) => u.status == 'ready_for_handover')
                      .toList();
                  final handedOver = units
                      .where((u) => u.status == 'handed_over')
                      .toList();
                  final inProgress = units
                      .where(
                        (u) =>
                            u.status != 'ready_for_handover' &&
                            u.status != 'handed_over',
                      )
                      .toList();

                  final filter = controller.filterGroup.value;
                  final filtered = switch (filter) {
                    'ready' => ready,
                    'completed' => handedOver,
                    'in_progress' => inProgress,
                    _ => units,
                  };

                  return ListView(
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
                            Text(
                              isId ? 'Progres serah terima' : 'Handover progress',
                              style: type.h3.copyWith(color: colors.textPrimary),
                            ),
                            const SizedBox(height: KSpacing.s12),
                            KProgressRuler(
                              current: handedOver.length,
                              total: units.length,
                              summaryLabel: isId
                                  ? '${handedOver.length} / ${units.length} unit selesai'
                                  : '${handedOver.length} / ${units.length} units handed over',
                              semanticsLabel:
                                  '${handedOver.length} of ${units.length} units handed over',
                            ),
                            const SizedBox(height: KSpacing.s12),
                            Wrap(
                              spacing: KSpacing.s8,
                              runSpacing: KSpacing.s8,
                              children: [
                                _FilterChip(
                                  label: isId
                                      ? 'Semua (${units.length})'
                                      : 'All (${units.length})',
                                  selected: filter == 'all',
                                  onSelected: () =>
                                      controller.filterGroup.value = 'all',
                                ),
                                _FilterChip(
                                  label: isId
                                      ? 'Siap (${ready.length})'
                                      : 'Ready (${ready.length})',
                                  selected: filter == 'ready',
                                  onSelected: () =>
                                      controller.filterGroup.value = 'ready',
                                ),
                                _FilterChip(
                                  label: isId
                                      ? 'Berjalan (${inProgress.length})'
                                      : 'In progress (${inProgress.length})',
                                  selected: filter == 'in_progress',
                                  onSelected: () => controller
                                      .filterGroup.value = 'in_progress',
                                ),
                                _FilterChip(
                                  label: isId
                                      ? 'Selesai (${handedOver.length})'
                                      : 'Completed (${handedOver.length})',
                                  selected: filter == 'completed',
                                  onSelected: () => controller
                                      .filterGroup.value = 'completed',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: KSpacing.s16),
                      if (filtered.isEmpty)
                        EmptyState(
                          icon: LucideIcons.keyRound,
                          headline: isId
                              ? 'Tidak ada unit pada filter ini'
                              : 'No units in this group',
                          message: isId
                              ? 'Pilih filter lain untuk melihat semua unit.'
                              : 'Select another filter to view all units.',
                        )
                      else
                        KSection(
                          title: isId
                              ? 'Unit (${filtered.length})'
                              : 'Units (${filtered.length})',
                          children: [
                            for (final u in filtered)
                              KListRow(
                                key: ValueKey('hnd_unit_${u.id}'),
                                title: u.code,
                                supporting: [
                                  if (u.buildingName != null) u.buildingName!,
                                  if (u.floorLabel != null)
                                    'Floor ${u.floorLabel}',
                                ].join(', '),
                                leading: Icon(
                                  LucideIcons.keyRound,
                                  color: colors.structural,
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _unitStatusChip(u.status, isId: isId),
                                    const SizedBox(width: KSpacing.s4),
                                    Icon(
                                      LucideIcons.chevronRight,
                                      color: colors.textSecondary,
                                    ),
                                  ],
                                ),
                                onTap: () => Get.toNamed<void>(
                                  AdminRoutes.handoverDetail
                                      .replaceFirst(':unitId', u.id),
                                ),
                              ),
                          ],
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      );
    });
  }

  StatusChip _unitStatusChip(String status, {required bool isId}) {
    return switch (status) {
      'handed_over' => StatusChip(
          label: isId ? 'Selesai' : 'Handed over',
          icon: LucideIcons.keyRound,
          tone: KStatusTone.success,
        ),
      'ready_for_handover' => StatusChip(
          label: isId ? 'Siap' : 'Ready',
          icon: LucideIcons.checkCircle2,
          tone: KStatusTone.info,
        ),
      'defects_open' => StatusChip(
          label: isId ? 'Ada temuan' : 'Defects open',
          icon: LucideIcons.alertCircle,
          tone: KStatusTone.warning,
        ),
      _ => StatusChip(
          label: status.replaceAll('_', ' '),
          icon: LucideIcons.circleDot,
          tone: KStatusTone.neutral,
        ),
    };
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }
}
