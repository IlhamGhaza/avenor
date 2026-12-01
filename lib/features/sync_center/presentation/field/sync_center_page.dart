import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_manager.dart';
import '../../../../core/domain/enums.dart';
import '../../../../core/sync/outbox_dao.dart';
import '../../../../core/sync/sync_coordinator.dart';
import '../../../../design_system/components/empty_state.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_progress_ruler.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/sync_badge.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';

class SyncCenterController extends GetxController {
  SyncCenterController(this._dbManager, this._coordinator);

  final DatabaseManager _dbManager;
  final SyncCoordinator _coordinator;

  final operations = <SyncOperation>[].obs;

  @override
  void onInit() {
    super.onInit();
    if (_dbManager.isOpen) {
      OutboxDao(_dbManager.db).watchOperations().listen(operations.assignAll);
    }
  }

  Future<void> syncNow() => _coordinator.syncNow();

  Future<void> retryOp(String opId) async {
    if (!_dbManager.isOpen) return;
    await OutboxDao(_dbManager.db).retryOperation(opId);
    _coordinator.nudge();
  }

  Future<void> useServerVersion(String opId) async {
    if (!_dbManager.isOpen) return;
    await OutboxDao(_dbManager.db).discardOperation(opId);
    await _coordinator.syncNow();
  }
}

class SyncCenterPage extends GetView<SyncCenterController> {
  const SyncCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final coordinator = Get.find<SyncCoordinator>();

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: const Text('Sync Center')),
      body: Obx(() {
        final summary = coordinator.summary.value;
        final ops = controller.operations
            .where((o) => o.status != 'succeeded' && o.status != 'cancelled')
            .toList();
        final total = controller.operations.length;
        final synced = controller.operations
            .where((o) => o.status == 'succeeded')
            .length;

        return ListView(
          padding: const EdgeInsets.all(KSpacing.s16),
          children: [
            KSection(
              title: 'Queue status',
              children: [
                Padding(
                  padding: const EdgeInsets.all(KSpacing.s16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      KProgressRuler(
                        current: total == 0 ? 1 : synced,
                        total: total == 0 ? 1 : total,
                        summaryLabel: total == 0
                            ? 'All changes synced'
                            : '$synced / $total operations synced',
                        semanticsLabel: 'Sync progress',
                      ),
                      const SizedBox(height: KSpacing.s12),
                      Text(
                        'Pending: ${summary.pendingCount} · Failed: ${summary.failedCount} · Conflicts: ${summary.conflictCount}',
                        style: type.body.copyWith(color: colors.textSecondary),
                      ),
                      const SizedBox(height: KSpacing.s16),
                      KButton(
                        label: 'Sync now',
                        icon: LucideIcons.refreshCw,
                        isLoading: summary.isSyncing,
                        onPressed: controller.syncNow,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: KSpacing.s16),
            if (ops.isEmpty)
              const EmptyState(
                icon: LucideIcons.cloudCheck,
                headline: 'Everything is synced',
                message: 'No pending uploads or failed operations.',
              )
            else
              KSection(
                title: 'Operations (${ops.length})',
                children: [
                  for (final op in ops)
                    KListRow(
                      title: '${op.entityType} · ${op.opType}',
                      supporting: op.lastErrorMessage ?? op.status,
                      leading: SyncBadge(
                        state: switch (op.status) {
                          'failed' => SyncState.failed,
                          'conflict' => SyncState.conflict,
                          'in_flight' => SyncState.syncing,
                          _ => SyncState.pending,
                        },
                        label: op.status,
                      ),
                      trailing: op.status == 'conflict'
                          ? KButton(
                              label: 'Use server',
                              variant: KButtonVariant.secondary,
                              isCompact: true,
                              onPressed: () =>
                                  controller.useServerVersion(op.id),
                            )
                          : (op.status == 'failed'
                              ? KButton(
                                  label: 'Retry',
                                  variant: KButtonVariant.secondary,
                                  isCompact: true,
                                  onPressed: () => controller.retryOp(op.id),
                                )
                              : null),
                    ),
                ],
              ),
          ],
        );
      }),
    );
  }
}
