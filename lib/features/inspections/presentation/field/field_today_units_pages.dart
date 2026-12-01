import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/database/database_manager.dart';
import '../../../../core/domain/enums.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../core/security/session_service.dart';
import '../../../../core/sync/sync_coordinator.dart';
import '../../../../design_system/components/empty_state.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_state_view.dart';
import '../../../../design_system/components/k_title_block.dart';
import '../../../../design_system/components/status_chip.dart';
import '../../../../design_system/components/sync_badge.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../projects/domain/entities/project_models.dart';
import '../../../projects/domain/repositories/project_repository.dart';
import '../../domain/entities/inspection_models.dart';
import '../../domain/repositories/inspection_repository.dart';

class FieldTodayController extends GetxController {
  FieldTodayController(this._repo, this._sync);
  final InspectionRepository _repo;
  final SyncCoordinator _sync;

  final state = Rx<ViewState<List<Inspection>>>(const Loading());

  @override
  void onInit() {
    super.onInit();
    _repo.watchLocalInspections().listen((local) {
      if (local.isNotEmpty) {
        state.value = Success(local);
      }
    });
    refreshList();
  }

  Future<void> refreshList() async {
    final res = await _repo.listInspections(assignee: 'me');
    switch (res) {
      case Ok(:final value):
        state.value = value.isEmpty ? const Empty() : Success(value);
      case Err(:final failure):
        if (state.value is! Success<List<Inspection>>) {
          state.value = Failure(failure);
        }
    }
    await _sync.syncNow();
  }
}

class FieldTodayView extends GetView<FieldTodayController> {
  const FieldTodayView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final sync = Get.find<SyncCoordinator>();

    return Obx(
      () => RefreshIndicator(
        onRefresh: controller.refreshList,
        child: KStateView<List<Inspection>>(
          state: controller.state.value,
          onRetry: controller.refreshList,
          emptyBuilder: (_) => const EmptyState(
            icon: LucideIcons.calendarCheck,
            headline: 'No inspections scheduled today',
            message: 'Scheduled inspections assigned to you will appear here.',
          ),
          builder: (context, items) => ListView(
            padding: const EdgeInsets.all(KSpacing.s16),
            children: [
              if (sync.summary.value.pendingCount > 0 ||
                  sync.summary.value.failedCount > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: KSpacing.s12),
                  child: KSection(
                    title: 'Sync status',
                    children: [
                      KListRow(
                        title:
                            '${sync.summary.value.pendingCount} waiting to sync',
                        supporting: sync.summary.value.failedCount > 0
                            ? '${sync.summary.value.failedCount} failed'
                            : null,
                        leading: const SyncBadge(
                          state: SyncState.pending,
                          label: 'Waiting to sync',
                        ),
                        onTap: () => Get.toNamed<void>('/field/sync'),
                      ),
                    ],
                  ),
                ),
              KSection(
                title: 'Inspections (${items.length})',
                children: [
                  for (final ins in items)
                    KListRow(
                      title: ins.unitCode ?? ins.unitId,
                      supporting: [
                        if (ins.buildingName != null) ins.buildingName!,
                        if (ins.floorLabel != null) 'Floor ${ins.floorLabel}',
                        if (ins.scheduledFor != null) ins.scheduledFor!,
                      ].join(' · '),
                      leading: ins.syncStatus == 'synced'
                          ? Icon(
                              LucideIcons.clipboardCheck,
                              color: colors.structural,
                            )
                          : SyncBadge(
                              state: ins.syncStatus == 'failed'
                                  ? SyncState.failed
                                  : SyncState.pending,
                              label: ins.syncStatus,
                            ),
                      trailing: StatusChip(
                        label: ins.status,
                        icon: LucideIcons.circleDot,
                        tone: ins.status == 'approved'
                            ? KStatusTone.success
                            : ins.status == 'returned'
                                ? KStatusTone.danger
                                : KStatusTone.info,
                      ),
                      onTap: () =>
                          Get.toNamed<void>('/field/inspections/${ins.id}'),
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

class FieldUnitsController extends GetxController {
  FieldUnitsController(this._projects, this._session, this._dbManager);
  final ProjectRepository _projects;
  final SessionService _session;
  final DatabaseManager _dbManager;

  final state = Rx<ViewState<List<PropertyUnit>>>(const Loading());
  final query = ''.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    state.value = const Loading();
    final org = _session.activeOrganization;
    final pid = org?.projects.firstOrNull?.projectId;
    if (pid == null) {
      state.value = const Empty();
      return;
    }

    final res = await _projects.listUnits(
      pid,
      query: query.value.isEmpty ? null : query.value,
    );
    switch (res) {
      case Ok(:final value):
        state.value = value.isEmpty ? const Empty() : Success(value);
      case Err(:final failure):
        if (_dbManager.isOpen) {
          final rows = await _dbManager.db.select(_dbManager.db.cachedUnits).get();
          if (rows.isNotEmpty) {
            state.value = Success([
              for (final r in rows)
                PropertyUnit(
                  id: r.id,
                  projectId: r.projectId,
                  code: r.code,
                  buildingName: r.buildingName,
                  floorLabel: r.floorLabel,
                  status: r.status,
                  handoverStatus: r.handoverStatus,
                ),
            ]);
            return;
          }
        }
        state.value = Failure(failure);
    }
  }
}

class FieldUnitsView extends GetView<FieldUnitsController> {
  const FieldUnitsView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            KSpacing.s16,
            KSpacing.s12,
            KSpacing.s16,
            0,
          ),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search unit code...',
              prefixIcon: Icon(LucideIcons.search),
            ),
            onSubmitted: (v) {
              controller.query.value = v.trim();
              controller.load();
            },
          ),
        ),
        Expanded(
          child: Obx(
            () => RefreshIndicator(
              onRefresh: controller.load,
              child: KStateView<List<PropertyUnit>>(
                state: controller.state.value,
                onRetry: controller.load,
                emptyBuilder: (_) => const EmptyState(
                  icon: LucideIcons.building2,
                  headline: 'No units found',
                  message: 'Units in your assigned projects will appear here.',
                ),
                builder: (context, items) => ListView(
                  padding: const EdgeInsets.all(KSpacing.s16),
                  children: [
                    KSection(
                      title: 'Units (${items.length})',
                      children: [
                        for (final u in items)
                          KListRow(
                            title: u.code,
                            supporting: [
                              if (u.buildingName != null) u.buildingName!,
                              if (u.floorLabel != null) 'Floor ${u.floorLabel}',
                            ].join(', '),
                            trailing: Icon(
                              LucideIcons.chevronRight,
                              color: colors.textSecondary,
                            ),
                            onTap: () =>
                                Get.toNamed<void>('/field/units/${u.id}'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class FieldUnitDetailController extends GetxController {
  FieldUnitDetailController(this._projects, this.unitId);
  final ProjectRepository _projects;
  final String unitId;

  final state = Rx<ViewState<PropertyUnit>>(const Loading());
  final rooms = <Room>[].obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    state.value = const Loading();
    final res = await _projects.getUnit(unitId);
    final rRes = await _projects.listRooms(unitId);
    if (rRes case Ok(:final value)) rooms.assignAll(value);
    state.value = switch (res) {
      Ok(:final value) => Success(value),
      Err(:final failure) => Failure(failure),
    };
  }
}

class FieldUnitDetailPage extends GetView<FieldUnitDetailController> {
  const FieldUnitDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: const Text('Unit detail')),
      body: Obx(
        () => KStateView<PropertyUnit>(
          state: controller.state.value,
          onRetry: controller.load,
          builder: (context, unit) => ListView(
            padding: const EdgeInsets.all(KSpacing.s16),
            children: [
              KTitleBlock(
                code: unit.code,
                locationLine: [
                  if (unit.buildingName != null) unit.buildingName!,
                  if (unit.floorLabel != null) 'Floor ${unit.floorLabel}',
                ].join(', '),
              ),
              const SizedBox(height: KSpacing.s16),
              KSection(
                title: 'Rooms (${controller.rooms.length})',
                children: [
                  for (final r in controller.rooms)
                    KListRow(
                      title: r.name,
                      leading: Icon(
                        LucideIcons.doorOpen,
                        color: colors.structural,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: KSpacing.s16),
              KSection(
                title: 'Handover',
                children: [
                  KListRow(
                    title: 'Open unit handover',
                    supporting: 'Review eligibility, checklist, and approvals',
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
            ],
          ),
        ),
      ),
    );
  }
}
