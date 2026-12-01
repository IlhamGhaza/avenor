import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/field/field_routes.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_manager.dart';
import '../../../../core/domain/enums.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/domain/ui_effect.dart';
import '../../../../core/security/session_service.dart';
import '../../../../core/sync/bootstrap_service.dart';
import '../../../../core/sync/outbox_dao.dart';
import '../../../../core/sync/storage_watchdog.dart';
import '../../../../core/sync/sync_coordinator.dart';
import '../../../../design_system/components/empty_state.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_effect_listener.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_progress_ruler.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/sync_badge.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';

class SyncCenterController extends GetxController {
  SyncCenterController(
    this._dbManager,
    this._coordinator,
    this._session,
  );

  final DatabaseManager _dbManager;
  final SyncCoordinator _coordinator;
  final SessionService _session;

  final operations = <SyncOperation>[].obs;
  final isPreparingOffline = false.obs;
  final bootstrapPreview = Rxn<BootstrapPreview>();
  final selectedProjectId = RxnString();
  final effects = UiEffectBus();

  @override
  void onInit() {
    super.onInit();
    if (_dbManager.isOpen) {
      OutboxDao(_dbManager.db).watchOperations().listen(operations.assignAll);
    }
    final projects = _session.activeOrganization?.projects ?? const [];
    if (projects.isNotEmpty) {
      selectedProjectId.value = projects.first.projectId;
    }
    _coordinator.refreshStorage();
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

  Future<void> previewOfflineBundle() async {
    final projectId = selectedProjectId.value;
    if (projectId == null || projectId.isEmpty) return;
    isPreparingOffline.value = true;
    final res = await _coordinator.bootstrapService.fetchPreview(projectId);
    isPreparingOffline.value = false;
    switch (res) {
      case Ok(:final value):
        bootstrapPreview.value = value;
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  Future<void> downloadOfflineBundle() async {
    final preview = bootstrapPreview.value;
    if (preview == null || !_dbManager.isOpen) return;
    isPreparingOffline.value = true;
    final res = await _coordinator.bootstrapService.applyBootstrap(
      _dbManager.db,
      preview,
    );
    isPreparingOffline.value = false;
    switch (res) {
      case Ok():
        bootstrapPreview.value = null;
        await _coordinator.refreshStorage();
        effects.emit(const ShowMessage(MessageKey.syncCompleted));
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  Future<void> cleanupStorage() async {
    await _coordinator.cleanupExpiredOriginals();
    effects.emit(const ShowMessage(MessageKey.savedOnPhone));
  }

  @override
  void onClose() {
    effects.dispose();
    super.onClose();
  }

  static String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }
}

class SyncCenterPage extends GetView<SyncCenterController> {
  const SyncCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final coordinator = Get.find<SyncCoordinator>();

    return KEffectListener(
      bus: controller.effects,
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(title: const Text('Sync Center')),
        body: Obx(() {
          final summary = coordinator.summary.value;
          final storage = coordinator.storageSnapshot.value;
          final progressMap = coordinator.uploadProgress;

          final conflicts = controller.operations
              .where((o) => o.status == 'conflict')
              .toList();
          final failed = controller.operations
              .where((o) => o.status == 'failed')
              .toList();
          final pending = controller.operations
              .where((o) => o.status == 'pending' || o.status == 'in_flight')
              .toList();

          final total = controller.operations.length;
          final synced = controller.operations
              .where((o) => o.status == 'succeeded')
              .length;

          return LayoutBuilder(
            builder: (context, constraints) {
              final pad = constraints.maxWidth >= 600
                  ? KSpacing.s24
                  : KSpacing.s16;
              return ListView(
                padding: EdgeInsets.all(pad),
                children: [
                  if (storage != null && storage.showWarning) ...[
                    _StorageWarningCard(storage: storage),
                    const SizedBox(height: KSpacing.s16),
                  ],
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
                              'Waiting: ${summary.pendingCount}, Failed: ${summary.failedCount}, Needs decision: ${summary.conflictCount}',
                              style: type.body.copyWith(
                                color: colors.textSecondary,
                              ),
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
                  if (conflicts.isNotEmpty) ...[
                    KSection(
                      title: 'Needs your decision (${conflicts.length})',
                      children: [
                        for (final op in conflicts)
                          KListRow(
                            title: '${op.entityType} (${op.opType})',
                            supporting:
                                op.lastErrorMessage ?? op.lastErrorCode ?? 'Conflict',
                            leading: const SyncBadge(
                              state: SyncState.conflict,
                              label: 'Conflict',
                            ),
                            trailing: KButton(
                              label: 'Review',
                              variant: KButtonVariant.secondary,
                              isCompact: true,
                              onPressed: () => Get.toNamed<void>(
                                FieldRoutes.syncConflict
                                    .replaceFirst(':opId', op.id),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: KSpacing.s16),
                  ],
                  if (failed.isNotEmpty) ...[
                    KSection(
                      title: 'Failed (${failed.length})',
                      children: [
                        for (final op in failed)
                          KListRow(
                            title: '${op.entityType} (${op.opType})',
                            supporting:
                                '${op.lastErrorCode ?? 'ERROR'}: ${op.lastErrorMessage ?? 'Permanent error'} (attempts: ${op.attempts})',
                            leading: const SyncBadge(
                              state: SyncState.failed,
                              label: 'Failed',
                            ),
                            trailing: KButton(
                              label: 'Retry',
                              variant: KButtonVariant.secondary,
                              isCompact: true,
                              onPressed: () => controller.retryOp(op.id),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: KSpacing.s16),
                  ],
                  if (pending.isNotEmpty) ...[
                    KSection(
                      title: 'Waiting to sync (${pending.length})',
                      children: [
                        for (final op in pending)
                          _PendingOpRow(
                            op: op,
                            progress: progressMap[op.entityId],
                          ),
                      ],
                    ),
                    const SizedBox(height: KSpacing.s16),
                  ],
                  if (conflicts.isEmpty && failed.isEmpty && pending.isEmpty) ...[
                    const EmptyState(
                      icon: LucideIcons.cloudCheck,
                      headline: 'Everything is synced',
                      message: 'No pending uploads or failed operations.',
                    ),
                    const SizedBox(height: KSpacing.s16),
                  ],
                  _PrepareOfflineSection(controller: controller),
                  const SizedBox(height: KSpacing.s16),
                  _StorageSection(
                    storage: storage,
                    onCleanup: controller.cleanupStorage,
                  ),
                ],
              );
            },
          );
        }),
      ),
    );
  }
}

class _PendingOpRow extends StatelessWidget {
  const _PendingOpRow({required this.op, this.progress});

  final SyncOperation op;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final stillTrying = OutboxDao.isStillTrying(op);
    final supporting = stillTrying
        ? 'Still trying — last error: ${op.lastErrorMessage ?? op.lastErrorCode ?? 'Network'} (${op.attempts} attempts)'
        : (progress != null
            ? 'Uploading ${(progress! * 100).round()}%'
            : (op.attempts > 0
                ? 'Retrying (attempt ${op.attempts})'
                : 'Waiting for connection'));

    return KListRow(
      title: '${op.entityType} (${op.opType})',
      supporting: supporting,
      leading: SyncBadge(
        state: op.status == 'in_flight' ? SyncState.syncing : SyncState.pending,
        label: op.status == 'in_flight' ? 'Syncing' : 'Waiting',
      ),
    );
  }
}

class _StorageWarningCard extends StatelessWidget {
  const _StorageWarningCard({required this.storage});
  final StorageSnapshot storage;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final isBlocked = !storage.canCapture;

    return Container(
      padding: const EdgeInsets.all(KSpacing.s16),
      decoration: BoxDecoration(
        color: isBlocked ? colors.dangerTint : colors.warningTint,
        borderRadius: KRadii.mdAll,
        border: Border.all(
          color: isBlocked ? colors.dangerText : colors.warningText,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isBlocked ? LucideIcons.octagonAlert : LucideIcons.triangleAlert,
            color: isBlocked ? colors.dangerText : colors.warningText,
            size: 20,
          ),
          const SizedBox(width: KSpacing.s12),
          Expanded(
            child: Text(
              isBlocked
                  ? 'Storage critically low (below 300 MB). Camera capture is paused until space is freed.'
                  : 'Storage is getting low (below 1 GB). Free space to avoid losing photo capture access.',
              style: type.body.copyWith(
                color: isBlocked ? colors.dangerText : colors.warningText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrepareOfflineSection extends StatelessWidget {
  const _PrepareOfflineSection({required this.controller});
  final SyncCenterController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;

    return KSection(
      title: 'Prepare for offline',
      children: [
        Padding(
          padding: const EdgeInsets.all(KSpacing.s16),
          child: Obx(() {
            final preview = controller.bootstrapPreview.value;
            final busy = controller.isPreparingOffline.value;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Download assigned projects, templates, and floor plans before heading on site.',
                  style: type.body.copyWith(color: colors.textSecondary),
                ),
                const SizedBox(height: KSpacing.s12),
                if (preview != null) ...[
                  Text(
                    'Estimated download: ${SyncCenterController.formatBytes(preview.estimatedBytes)}',
                    style: type.label.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: KSpacing.s12),
                  KButton(
                    label: 'Download offline package',
                    icon: LucideIcons.download,
                    isLoading: busy,
                    onPressed: controller.downloadOfflineBundle,
                  ),
                ] else
                  KButton(
                    label: 'Check offline download size',
                    icon: LucideIcons.hardDriveDownload,
                    variant: KButtonVariant.secondary,
                    isLoading: busy,
                    onPressed: controller.previewOfflineBundle,
                  ),
              ],
            );
          }),
        ),
      ],
    );
  }
}

class _StorageSection extends StatelessWidget {
  const _StorageSection({required this.storage, required this.onCleanup});
  final StorageSnapshot? storage;
  final VoidCallback onCleanup;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final used = SyncCenterController.formatBytes(storage?.evidenceBytes ?? 0);
    final free = storage?.freeBytes != null
        ? SyncCenterController.formatBytes(storage!.freeBytes!)
        : 'Unknown';

    return KSection(
      title: 'Storage on this phone',
      children: [
        Padding(
          padding: const EdgeInsets.all(KSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Evidence files: $used (Available: $free)',
                style: type.body.copyWith(color: colors.textSecondary),
              ),
              const SizedBox(height: KSpacing.s12),
              KButton(
                label: 'Clean up synced originals',
                icon: LucideIcons.trash2,
                variant: KButtonVariant.secondary,
                onPressed: onCleanup,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
