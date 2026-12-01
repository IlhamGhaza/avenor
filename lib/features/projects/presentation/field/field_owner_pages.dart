import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/domain/enums.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../core/security/session_service.dart';
import '../../../../design_system/components/empty_state.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_state_view.dart';
import '../../../../design_system/components/status_chip.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';
import '../../../defects/domain/entities/defect_models.dart';
import '../../../defects/domain/repositories/defect_repository.dart';
import '../../../inspections/domain/entities/inspection_models.dart';
import '../../../inspections/domain/repositories/inspection_repository.dart';
import '../../domain/entities/project_models.dart';
import '../../domain/repositories/project_repository.dart';

class FieldOwnerController extends GetxController {
  FieldOwnerController(
    this._projects,
    this._inspections,
    this._defects,
    this._session,
  );

  final ProjectRepository _projects;
  final InspectionRepository _inspections;
  final DefectRepository _defects;
  final SessionService _session;

  final unitState = Rx<ViewState<PropertyUnit>>(const Loading());
  final inspections = <Inspection>[].obs;
  final defectsState = Rx<ViewState<List<Defect>>>(const Loading());

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    unitState.value = const Loading();
    defectsState.value = const Loading();

    final pid = _session.activeOrganization?.projects.firstOrNull?.projectId;
    if (pid == null) {
      unitState.value = const Empty();
      defectsState.value = const Empty();
      return;
    }

    final uRes = await _projects.listUnits(pid);
    switch (uRes) {
      case Ok(:final value):
        if (value.isEmpty) {
          unitState.value = const Empty();
        } else {
          unitState.value = Success(value.first);
        }
      case Err(:final failure):
        unitState.value = Failure(failure);
    }

    final iRes = await _inspections.listInspections(
      projectId: pid,
      status: 'approved',
    );
    if (iRes case Ok(:final value)) inspections.assignAll(value);

    final dRes = await _defects.listDefects(projectId: pid);
    defectsState.value = switch (dRes) {
      Ok(:final value) => value.isEmpty ? const Empty() : Success(value),
      Err(:final failure) => Failure(failure),
    };
  }
}

class FieldOwnerMyUnitView extends GetView<FieldOwnerController> {
  const FieldOwnerMyUnitView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;

    return Obx(
      () => RefreshIndicator(
        onRefresh: controller.load,
        child: KStateView<PropertyUnit>(
          state: controller.unitState.value,
          onRetry: controller.load,
          emptyBuilder: (_) => const EmptyState(
            icon: LucideIcons.home,
            headline: 'Your unit is being prepared',
            message: 'Unit details will appear once assigned.',
          ),
          builder: (context, unit) => ListView(
            padding: const EdgeInsets.all(KSpacing.s16),
            children: [
              Text(
                unit.code,
                style: type.display.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: KSpacing.s4),
              Text(
                [
                  if (unit.buildingName != null) unit.buildingName!,
                  if (unit.floorLabel != null) 'Floor ${unit.floorLabel}',
                ].join(', '),
                style: type.body.copyWith(color: colors.textSecondary),
              ),
              const SizedBox(height: KSpacing.s24),
              KSection(
                title: 'Digital handover',
                children: [
                  KListRow(
                    title: 'Review unit handover',
                    supporting: 'Check eligibility, documents, and accept or reject handover',
                    leading: Icon(
                      LucideIcons.keyRound,
                      color: colors.structural,
                    ),
                    trailing: Icon(
                      LucideIcons.chevronRight,
                      color: colors.textSecondary,
                    ),
                    onTap: () => Get.toNamed<void>('/field/handover/${unit.id}'),
                  ),
                ],
              ),
              const SizedBox(height: KSpacing.s16),
              KSection(
                title: 'Inspection summary',
                children: [
                  if (controller.inspections.isEmpty)
                    const KListRow(
                      title: 'Your unit is being inspected',
                      supporting: 'Approved inspection summaries will appear here.',
                    )
                  else
                    for (final ins in controller.inspections)
                      KListRow(
                        title: 'Inspection (${ins.inspectionType})',
                        supporting: ins.submittedAt ?? ins.scheduledFor,
                        trailing: const StatusChip(
                          label: 'Completed',
                          icon: LucideIcons.checkCircle2,
                          tone: KStatusTone.success,
                        ),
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

class FieldOwnerDefectsView extends GetView<FieldOwnerController> {
  const FieldOwnerDefectsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => RefreshIndicator(
        onRefresh: controller.load,
        child: KStateView<List<Defect>>(
          state: controller.defectsState.value,
          onRetry: controller.load,
          emptyBuilder: (_) => const EmptyState(
            icon: LucideIcons.checkCircle2,
            headline: 'No items to report',
            message: 'Everything in your unit looks good.',
          ),
          builder: (context, items) => ListView(
            padding: const EdgeInsets.all(KSpacing.s16),
            children: [
              KSection(
                title: 'Items (${items.length})',
                children: [
                  for (final d in items)
                    KListRow(
                      title: d.title,
                      supporting: d.roomName,
                      trailing: StatusChip(
                        label: _ownerStatusLabel(d.status),
                        icon: LucideIcons.circleDot,
                        tone: d.status == 'verified' || d.status == 'closed'
                            ? KStatusTone.success
                            : KStatusTone.info,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _ownerStatusLabel(String status) => switch (status) {
        'verified' || 'closed' => 'Repaired and checked',
        'assigned' || 'in_progress' || 'ready_for_verification' =>
          'Repair in progress',
        _ => 'Reported',
      };
}
