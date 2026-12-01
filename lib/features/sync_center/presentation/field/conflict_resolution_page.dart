import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_manager.dart';
import '../../../../core/domain/ui_effect.dart';
import '../../../../core/sync/outbox_dao.dart';
import '../../../../core/sync/sync_coordinator.dart';
import '../../../../design_system/components/empty_state.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_effect_listener.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_title_block.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';

/// Per-field diff row for `VERSION_CONFLICT` (`OFFLINE_SYNC_DESIGN.md` §7).
final class ConflictFieldDiff {
  const ConflictFieldDiff({
    required this.field,
    required this.localValue,
    required this.serverValue,
  });

  final String field;
  final Object? localValue;
  final Object? serverValue;

  bool get isDifferent => '$localValue' != '$serverValue';
}

/// Controller for `F-SYN-02` Conflict Resolution (`M2-03`, `US-SYNC-03`).
class ConflictResolutionController extends GetxController {
  ConflictResolutionController(
    this._dbManager,
    this._coordinator,
    this.opId,
  );

  final DatabaseManager _dbManager;
  final SyncCoordinator _coordinator;
  final String opId;

  final operation = Rxn<SyncOperation>();
  final isLoading = true.obs;
  final isSubmitting = false.obs;
  final fieldChoices = <String, bool>{}.obs; // true = mine, false = server
  final effects = UiEffectBus();

  Map<String, dynamic> get localPayload {
    final op = operation.value;
    if (op == null) return const {};
    try {
      return (jsonDecode(op.payload) as Map<String, dynamic>);
    } catch (_) {
      return const {};
    }
  }

  Map<String, dynamic> get serverSnapshot {
    final raw = operation.value?.serverSnapshotJson;
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : const {};
    } catch (_) {
      return const {};
    }
  }

  int get serverVersion =>
      (serverSnapshot['version'] as num?)?.toInt() ??
      (serverSnapshot['server_version'] as num?)?.toInt() ??
      ((operation.value?.baseVersion ?? 0) + 1);

  bool get isVersionConflict =>
      operation.value?.lastErrorCode == 'VERSION_CONFLICT';

  bool get isStatusConflict =>
      operation.value?.lastErrorCode == 'STATUS_CONFLICT';

  bool get isForbidden => operation.value?.lastErrorCode == 'FORBIDDEN';

  List<ConflictFieldDiff> get diffs {
    final local = localPayload;
    final server = serverSnapshot;
    const ignored = {'expected_version', 'id', 'client_time'};
    final keys = <String>{
      ...local.keys.where((k) => !ignored.contains(k)),
    };
    return [
      for (final k in keys)
        ConflictFieldDiff(
          field: k,
          localValue: local[k],
          serverValue: server[k],
        ),
    ];
  }

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    if (_dbManager.isOpen) {
      final op = await OutboxDao(_dbManager.db).getOperation(opId);
      operation.value = op;
      if (op != null) {
        final initial = <String, bool>{};
        for (final d in diffs) {
          initial[d.field] = true; // default to mine; user can toggle per-field
        }
        fieldChoices.assignAll(initial);
      }
    }
    isLoading.value = false;
  }

  void pickField(String field, {required bool useMine}) {
    fieldChoices[field] = useMine;
  }

  Future<void> keepMineRebased() async {
    final op = operation.value;
    if (op == null || !_dbManager.isOpen) return;
    isSubmitting.value = true;
    final merged = <String, Object?>{};
    final local = localPayload;
    final server = serverSnapshot;
    for (final entry in local.entries) {
      if (entry.key == 'expected_version') continue;
      final chooseMine = fieldChoices[entry.key] ?? true;
      merged[entry.key] = chooseMine ? entry.value : server[entry.key];
    }
    await OutboxDao(_dbManager.db).rebaseConflict(
      op.id,
      mergedPayload: merged,
      newBaseVersion: serverVersion,
    );
    _coordinator.nudge();
    isSubmitting.value = false;
    effects.emit(const ShowMessage(MessageKey.savedOnPhone));
    Get.back<bool>(result: true);
  }

  Future<void> useServerVersion() async {
    final op = operation.value;
    if (op == null || !_dbManager.isOpen) return;
    isSubmitting.value = true;
    await OutboxDao(_dbManager.db).discardOperation(op.id);
    await _coordinator.syncNow();
    isSubmitting.value = false;
    effects.emit(const ShowMessage(MessageKey.syncCompleted));
    Get.back<bool>(result: true);
  }

  Future<void> exportCopyToClipboard() async {
    final op = operation.value;
    if (op == null) return;
    final exportData = const JsonEncoder.withIndent('  ').convert({
      'operation_id': op.id,
      'entity_type': op.entityType,
      'entity_id': op.entityId,
      'op_type': op.opType,
      'error_code': op.lastErrorCode,
      'local_payload': localPayload,
      'server_snapshot': serverSnapshot,
    });
    await Clipboard.setData(ClipboardData(text: exportData));
    effects.emit(const ShowMessage(MessageKey.savedOnPhone));
  }

  @override
  void onClose() {
    effects.dispose();
    super.onClose();
  }
}

/// Conflict Resolution screen (`F-SYN-02`, `OFFLINE_SYNC_DESIGN.md` §7).
class ConflictResolutionPage extends GetView<ConflictResolutionController> {
  const ConflictResolutionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;

    return KEffectListener(
      bus: controller.effects,
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(title: const Text('Resolve conflict')),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }
          final op = controller.operation.value;
          if (op == null) {
            return const EmptyState(
              icon: LucideIcons.circleCheck,
              headline: 'No conflict found',
              message: 'This operation has already been resolved.',
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final pad = constraints.maxWidth >= 600
                  ? KSpacing.s24
                  : KSpacing.s16;
              return ListView(
                padding: EdgeInsets.all(pad),
                children: [
                  KTitleBlock(
                    code: '${op.entityType} (${op.opType})',
                    locationLine: op.lastErrorCode ?? 'CONFLICT',
                  ),
                  const SizedBox(height: KSpacing.s16),
                  if (controller.isVersionConflict) ...[
                    _VersionConflictBody(controller: controller),
                  ] else if (controller.isStatusConflict) ...[
                    _StatusConflictBody(
                      op: op,
                      server: controller.serverSnapshot,
                      type: type,
                      colors: colors,
                    ),
                  ] else ...[
                    _GenericConflictBody(
                      op: op,
                      isForbidden: controller.isForbidden,
                      type: type,
                      colors: colors,
                    ),
                  ],
                  const SizedBox(height: KSpacing.s24),
                  _ConflictActions(controller: controller),
                ],
              );
            },
          );
        }),
      ),
    );
  }
}

class _VersionConflictBody extends StatelessWidget {
  const _VersionConflictBody({required this.controller});
  final ConflictResolutionController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final diffs = controller.diffs;

    return KSection(
      title: 'Compare changes',
      children: [
        for (final diff in diffs)
          Padding(
            padding: const EdgeInsets.all(KSpacing.s16),
            child: Obx(() {
              final mineSelected = controller.fieldChoices[diff.field] ?? true;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          diff.field,
                          style: type.label.copyWith(color: colors.textPrimary),
                        ),
                      ),
                      if (diff.isDifferent)
                        Icon(
                          LucideIcons.gitCompare,
                          size: 16,
                          color: colors.dangerText,
                        ),
                    ],
                  ),
                  const SizedBox(height: KSpacing.s8),
                  _DiffOptionTile(
                    label: 'On this phone',
                    value: '${diff.localValue ?? '—'}',
                    selected: mineSelected,
                    onTap: () =>
                        controller.pickField(diff.field, useMine: true),
                  ),
                  const SizedBox(height: KSpacing.s8),
                  _DiffOptionTile(
                    label: 'On server',
                    value: '${diff.serverValue ?? '—'}',
                    selected: !mineSelected,
                    onTap: () =>
                        controller.pickField(diff.field, useMine: false),
                  ),
                ],
              );
            }),
          ),
      ],
    );
  }
}

class _DiffOptionTile extends StatelessWidget {
  const _DiffOptionTile({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String value;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;

    return Semantics(
      button: true,
      selected: selected,
      label: '$label: $value',
      child: InkWell(
        onTap: onTap,
        borderRadius: KRadii.smAll,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.all(KSpacing.s12),
          decoration: BoxDecoration(
            color: selected ? colors.surfaceSecondary : colors.surface,
            borderRadius: KRadii.smAll,
            border: Border.all(
              color: selected ? colors.selectedIndicator : colors.controlBorder,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected ? LucideIcons.circleCheck : LucideIcons.circle,
                size: 18,
                color: selected ? colors.selectedIndicator : colors.textSecondary,
              ),
              const SizedBox(width: KSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: type.caption.copyWith(color: colors.textSecondary),
                    ),
                    const SizedBox(height: KSpacing.s4),
                    Text(
                      value,
                      style: type.body.copyWith(color: colors.textPrimary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusConflictBody extends StatelessWidget {
  const _StatusConflictBody({
    required this.op,
    required this.server,
    required this.type,
    required this.colors,
  });

  final SyncOperation op;
  final Map<String, dynamic> server;
  final KTypography type;
  final KColors colors;

  @override
  Widget build(BuildContext context) {
    final serverStatus = server['status'] as String? ?? 'updated';
    final actor = server['updated_by_name'] as String?;
    final summary = actor != null
        ? 'This record was changed to "$serverStatus" by $actor before your action synced.'
        : 'This record was changed to "$serverStatus" on the server before your action synced.';

    return KSection(
      title: 'Status changed on server',
      children: [
        Padding(
          padding: const EdgeInsets.all(KSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(summary, style: type.bodyLarge.copyWith(color: colors.textPrimary)),
              const SizedBox(height: KSpacing.s8),
              Text(
                'Status transitions are never merged automatically. Review the latest state or discard your queued action.',
                style: type.body.copyWith(color: colors.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GenericConflictBody extends StatelessWidget {
  const _GenericConflictBody({
    required this.op,
    required this.isForbidden,
    required this.type,
    required this.colors,
  });

  final SyncOperation op;
  final bool isForbidden;
  final KTypography type;
  final KColors colors;

  @override
  Widget build(BuildContext context) {
    return KSection(
      title: isForbidden ? 'Access changed' : 'Sync conflict',
      children: [
        Padding(
          padding: const EdgeInsets.all(KSpacing.s16),
          child: Text(
            isForbidden
                ? 'You no longer have access to this project. Export a copy of your local work or discard it.'
                : (op.lastErrorMessage ??
                    'This record changed on the server. Keep a copy or use the server version.'),
            style: type.bodyLarge.copyWith(color: colors.textPrimary),
          ),
        ),
      ],
    );
  }
}

class _ConflictActions extends StatelessWidget {
  const _ConflictActions({required this.controller});
  final ConflictResolutionController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final busy = controller.isSubmitting.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (controller.isVersionConflict) ...[
            KButton(
              label: 'Apply selected changes',
              icon: LucideIcons.check,
              isLoading: busy,
              onPressed: controller.keepMineRebased,
            ),
            const SizedBox(height: KSpacing.s12),
          ],
          KButton(
            label: 'Copy local data',
            icon: LucideIcons.copy,
            variant: KButtonVariant.secondary,
            onPressed: busy ? null : controller.exportCopyToClipboard,
          ),
          const SizedBox(height: KSpacing.s12),
          KButton(
            label: 'Discard my changes and use server',
            icon: LucideIcons.trash2,
            variant: KButtonVariant.destructive,
            isLoading: busy,
            onPressed: () => _confirmDiscard(context),
          ),
        ],
      );
    });
  }

  Future<void> _confirmDiscard(BuildContext context) async {
    final op = controller.operation.value;
    if (op == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard local changes?'),
        content: Text(
          'Your queued "${op.opType}" change for ${op.entityType} (${op.entityId}) will be removed and replaced with the server version.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Discard changes'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.useServerVersion();
    }
  }
}
