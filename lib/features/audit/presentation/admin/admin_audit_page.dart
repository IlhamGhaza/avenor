import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/domain/enums.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../design_system/components/empty_state.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_state_view.dart';
import '../../../../design_system/components/status_chip.dart';
import '../../../../design_system/layout/list_detail_layout.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';
import '../../../projects/domain/entities/project_models.dart';
import '../../../projects/domain/repositories/project_repository.dart';
import '../../domain/entities/audit_models.dart';
import '../../domain/repositories/audit_repository.dart';

const _auditResourceTypes = <String>[
  'project',
  'unit',
  'inspection',
  'defect',
  'handover',
  'document',
];

class AdminAuditController extends GetxController {
  AdminAuditController(this._auditRepo, this._projectRepo);

  final AuditRepository _auditRepo;
  final ProjectRepository _projectRepo;

  final projects = <Project>[].obs;
  final selectedProjectId = RxnString();
  final resourceTypeFilter = RxnString();
  final actionFilter = RxnString();

  final state = Rx<ViewState<List<AuditEntry>>>(const Loading());
  final entries = <AuditEntry>[].obs;
  final selectedEntry = Rxn<AuditEntry>();
  final nextCursor = RxnString();
  final hasMore = false.obs;
  final isLoadingMore = false.obs;

  @override
  void onInit() {
    super.onInit();
    init();
  }

  Future<void> init() async {
    state.value = const Loading();
    final pRes = await _projectRepo.listProjects();
    switch (pRes) {
      case Err(:final failure):
        state.value = Failure(failure);
        return;
      case Ok(:final value):
        projects.assignAll(value);
        if (value.isEmpty) {
          state.value = const Empty();
          return;
        }
        selectedProjectId.value ??= value.first.id;
    }
    await load();
  }

  Future<void> selectProject(String projectId) async {
    selectedProjectId.value = projectId;
    selectedEntry.value = null;
    await load();
  }

  void setResourceType(String? type) {
    resourceTypeFilter.value = type;
    load();
  }

  void setActionFilter(String? action) {
    actionFilter.value = (action == null || action.trim().isEmpty)
        ? null
        : action.trim();
    load();
  }

  void clearFilters() {
    resourceTypeFilter.value = null;
    actionFilter.value = null;
    load();
  }

  Future<void> load() async {
    final pid = selectedProjectId.value;
    if (pid == null) return;
    state.value = const Loading();
    nextCursor.value = null;
    hasMore.value = false;

    final res = await _auditRepo.listProjectAudit(
      pid,
      resourceType: resourceTypeFilter.value,
      action: actionFilter.value,
    );
    switch (res) {
      case Ok(:final value):
        entries.assignAll(value.items);
        nextCursor.value = value.nextCursor;
        hasMore.value = value.hasMore;
        if (value.items.isNotEmpty) {
          selectedEntry.value ??= value.items.first;
        } else {
          selectedEntry.value = null;
        }
        state.value =
            value.items.isEmpty ? const Empty() : Success(entries.toList());
      case Err(:final failure):
        state.value = Failure(failure);
    }
  }

  Future<void> loadMore() async {
    final pid = selectedProjectId.value;
    final cursor = nextCursor.value;
    if (pid == null || cursor == null || !hasMore.value || isLoadingMore.value) {
      return;
    }
    isLoadingMore.value = true;
    final res = await _auditRepo.listProjectAudit(
      pid,
      resourceType: resourceTypeFilter.value,
      action: actionFilter.value,
      cursor: cursor,
    );
    isLoadingMore.value = false;
    if (res case Ok(:final value)) {
      entries.addAll(value.items);
      nextCursor.value = value.nextCursor;
      hasMore.value = value.hasMore;
      state.value = Success(entries.toList());
    }
  }
}

/// A-AUD-01 — Project audit log viewer (`FR-AUD-01`).
class AdminAuditPage extends GetView<AdminAuditController> {
  const AdminAuditPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final isId = Localizations.localeOf(context).languageCode == 'id';

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(isId ? 'Log audit' : 'Audit log'),
        actions: [
          IconButton(
            tooltip: isId ? 'Muat ulang' : 'Refresh',
            icon: const Icon(LucideIcons.refreshCw),
            onPressed: controller.load,
          ),
        ],
      ),
      body: Obx(() {
        final listPane = Column(
          children: [
            _AuditFilterHeader(isId: isId),
            Expanded(
              child: RefreshIndicator(
                onRefresh: controller.load,
                child: KStateView<List<AuditEntry>>(
                  state: controller.state.value,
                  onRetry: controller.load,
                  emptyBuilder: (_) => EmptyState(
                    icon: LucideIcons.scrollText,
                    headline: isId
                        ? 'Belum ada catatan audit'
                        : 'No audit entries',
                    message: isId
                        ? 'Ubah filter atau pilih proyek lain untuk melihat riwayat perubahan.'
                        : 'Adjust filters or pick another project to inspect change history.',
                    actionLabel: (controller.resourceTypeFilter.value != null ||
                            controller.actionFilter.value != null)
                        ? (isId ? 'Reset filter' : 'Clear filters')
                        : null,
                    onAction: (controller.resourceTypeFilter.value != null ||
                            controller.actionFilter.value != null)
                        ? controller.clearFilters
                        : null,
                  ),
                  builder: (context, items) {
                    final supportsListDetail =
                        MediaQuery.sizeOf(context).width >= 840;
                    return ListView(
                      padding: const EdgeInsets.all(KSpacing.s16),
                      children: [
                        KSection(
                          title: isId
                              ? 'Aktivitas (${items.length})'
                              : 'Activity (${items.length})',
                          children: [
                            for (final entry in items)
                              KListRow(
                                key: ValueKey('audit_${entry.id}'),
                                title: entry.action,
                                supporting: _entrySubtitle(entry),
                                trailing: entry.hasTransition
                                    ? StatusChip(
                                        label:
                                            '${entry.fromState ?? '—'} → ${entry.toState ?? '—'}',
                                        icon: LucideIcons.arrowRight,
                                        tone: KStatusTone.info,
                                      )
                                    : StatusChip(
                                        label: entry.resourceType,
                                        icon: LucideIcons.tag,
                                        tone: KStatusTone.neutral,
                                      ),
                                onTap: () {
                                  controller.selectedEntry.value = entry;
                                  if (!supportsListDetail) {
                                    _showDetailSheet(context, entry, isId);
                                  }
                                },
                              ),
                          ],
                        ),
                        if (controller.hasMore.value) ...[
                          const SizedBox(height: KSpacing.s16),
                          KButton(
                            label: isId ? 'Muat lebih banyak' : 'Load more',
                            variant: KButtonVariant.secondary,
                            isLoading: controller.isLoadingMore.value,
                            onPressed: controller.loadMore,
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        );

        final wide = MediaQuery.sizeOf(context).width >= 840;
        final selected = controller.selectedEntry.value;
        return ListDetailLayout(
          listPane: listPane,
          hasSelection: wide && selected != null,
          detailPane: selected != null
              ? SingleChildScrollView(
                  child: _AuditDetailBody(entry: selected, isId: isId),
                )
              : const SizedBox.shrink(),
          emptyDetail: EmptyState(
            icon: LucideIcons.scrollText,
            headline: isId ? 'Pilih entri audit' : 'Select an audit entry',
            message: isId
                ? 'Detail perubahan dan metadata akan tampil di sini.'
                : 'Field diffs and request metadata will appear here.',
          ),
        );
      }),
    );
  }

  String _entrySubtitle(AuditEntry entry) {
    final actor = entry.actorName ?? entry.actorUserId ?? 'System';
    final shortTime = entry.createdAt.length >= 16
        ? entry.createdAt.substring(0, 16).replaceFirst('T', ' ')
        : entry.createdAt;
    return '$actor · ${entry.resourceType} · $shortTime';
  }

  void _showDetailSheet(BuildContext context, AuditEntry entry, bool isId) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          maxChildSize: 0.9,
          builder: (_, scrollCtrl) => SingleChildScrollView(
            controller: scrollCtrl,
            child: _AuditDetailBody(entry: entry, isId: isId),
          ),
        ),
      ),
    );
  }
}

class _AuditFilterHeader extends GetView<AdminAuditController> {
  const _AuditFilterHeader({required this.isId});

  final bool isId;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Padding(
        padding: const EdgeInsets.fromLTRB(
          KSpacing.s16,
          KSpacing.s12,
          KSpacing.s16,
          KSpacing.s8,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (controller.projects.length > 1) ...[
              DropdownButtonFormField<String>(
                initialValue: controller.selectedProjectId.value,
                decoration: InputDecoration(
                  labelText: isId ? 'Proyek' : 'Project',
                ),
                items: [
                  for (final p in controller.projects)
                    DropdownMenuItem(
                      value: p.id,
                      child: Text('${p.code} — ${p.name}'),
                    ),
                ],
                onChanged: (v) {
                  if (v != null) controller.selectProject(v);
                },
              ),
              const SizedBox(height: KSpacing.s12),
            ],
            Wrap(
              spacing: KSpacing.s8,
              runSpacing: KSpacing.s8,
              children: [
                FilterChip(
                  label: Text(isId ? 'Semua' : 'All'),
                  selected: controller.resourceTypeFilter.value == null,
                  onSelected: (_) => controller.setResourceType(null),
                ),
                for (final rt in _auditResourceTypes)
                  FilterChip(
                    label: Text(rt),
                    selected: controller.resourceTypeFilter.value == rt,
                    onSelected: (selected) =>
                        controller.setResourceType(selected ? rt : null),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AuditDetailBody extends StatelessWidget {
  const _AuditDetailBody({required this.entry, required this.isId});

  final AuditEntry entry;
  final bool isId;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;

    return Padding(
      padding: const EdgeInsets.all(KSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(entry.action, style: type.h2.copyWith(color: colors.textPrimary)),
          const SizedBox(height: KSpacing.s8),
          Text(
            '${entry.actorName ?? entry.actorUserId ?? 'System'} · ${entry.createdAt}',
            style: type.body.copyWith(color: colors.textSecondary),
          ),
          if (entry.hasTransition) ...[
            const SizedBox(height: KSpacing.s12),
            Wrap(
              spacing: KSpacing.s8,
              runSpacing: KSpacing.s8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusChip(
                  label: entry.fromState ?? '—',
                  icon: LucideIcons.circleDot,
                  tone: KStatusTone.neutral,
                ),
                Icon(LucideIcons.arrowRight, size: 16, color: colors.textSecondary),
                StatusChip(
                  label: entry.toState ?? '—',
                  icon: LucideIcons.checkCircle2,
                  tone: KStatusTone.info,
                ),
              ],
            ),
          ],
          const SizedBox(height: KSpacing.s16),
          KSection(
            title: isId ? 'Sumber daya' : 'Resource',
            children: [
              KListRow(
                title: isId ? 'Tipe' : 'Type',
                supporting: entry.resourceType,
              ),
              KListRow(
                title: 'ID',
                supporting: entry.resourceId,
              ),
              KListRow(
                title: isId ? 'Terlihat pemilik' : 'Owner visible',
                supporting: entry.ownerVisible
                    ? (isId ? 'Ya' : 'Yes')
                    : (isId ? 'Tidak' : 'No'),
              ),
            ],
          ),
          if (entry.changes.isNotEmpty) ...[
            const SizedBox(height: KSpacing.s16),
            KSection(
              title: isId ? 'Perubahan' : 'Changes',
              children: [
                for (final kv in entry.changes.entries)
                  KListRow(
                    title: kv.key,
                    supporting: _formatDiffValue(kv.value),
                  ),
              ],
            ),
          ],
          if (entry.metadata.isNotEmpty) ...[
            const SizedBox(height: KSpacing.s16),
            KSection(
              title: 'Metadata',
              children: [
                for (final kv in entry.metadata.entries)
                  if (kv.value != null && '${kv.value}'.isNotEmpty)
                    KListRow(
                      title: kv.key,
                      supporting: '${kv.value}',
                    ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _formatDiffValue(Object? value) {
    if (value is List && value.length == 2) {
      return '${value[0] ?? '—'} → ${value[1] ?? '—'}';
    }
    return '${value ?? '—'}';
  }
}
