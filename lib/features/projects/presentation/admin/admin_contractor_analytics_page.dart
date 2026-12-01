import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/admin/admin_routes.dart';
import '../../../../core/domain/enums.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../design_system/components/empty_state.dart';
import '../../../../design_system/components/k_progress_ruler.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_state_view.dart';
import '../../../../design_system/components/status_chip.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';
import '../../domain/entities/project_models.dart';
import '../../domain/repositories/project_repository.dart';

enum ContractorSortField {
  assigned,
  slaCompliance,
  avgResolution,
  reworkRate,
  overdue,
}

class AdminContractorAnalyticsController extends GetxController {
  AdminContractorAnalyticsController(this._repo, {String? initialProjectId})
      : _initialProjectId = initialProjectId;

  final ProjectRepository _repo;
  final String? _initialProjectId;

  final projects = <Project>[].obs;
  final selectedProjectId = RxnString();
  final datePreset = 'all'.obs;
  final fromDate = RxnString();
  final toDate = RxnString();
  final sortField = ContractorSortField.assigned.obs;
  final sortAscending = false.obs;
  final state = Rx<ViewState<ContractorsAnalytics>>(const Loading());

  @override
  void onInit() {
    super.onInit();
    init();
  }

  Future<void> init() async {
    state.value = const Loading();
    final pRes = await _repo.listProjects();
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
        final hasInitial = _initialProjectId != null &&
            value.any((p) => p.id == _initialProjectId);
        selectedProjectId.value =
            hasInitial ? _initialProjectId : value.first.id;
    }
    await load();
  }

  Future<void> selectProject(String projectId) async {
    selectedProjectId.value = projectId;
    await load();
  }

  Future<void> setDatePreset(String preset) async {
    datePreset.value = preset;
    if (preset == 'all') {
      fromDate.value = null;
      toDate.value = null;
    } else {
      final now = DateTime.now().toUtc();
      final days = switch (preset) {
        '7d' => 7,
        '30d' => 30,
        '90d' => 90,
        _ => 30,
      };
      fromDate.value = _isoDate(now.subtract(Duration(days: days)));
      toDate.value = _isoDate(now);
    }
    await load();
  }

  Future<void> setCustomDateRange(DateTime start, DateTime end) async {
    datePreset.value = 'custom';
    fromDate.value = _isoDate(start);
    toDate.value = _isoDate(end);
    await load();
  }

  void setSort(ContractorSortField field) {
    if (sortField.value == field) {
      sortAscending.value = !sortAscending.value;
    } else {
      sortField.value = field;
      sortAscending.value = field == ContractorSortField.avgResolution;
    }
  }

  List<ContractorPerf> sorted(List<ContractorPerf> items) {
    final copy = List<ContractorPerf>.of(items);
    final asc = sortAscending.value ? 1 : -1;
    copy.sort((a, b) {
      final cmp = switch (sortField.value) {
        ContractorSortField.assigned =>
          a.assignedTotal.compareTo(b.assignedTotal),
        ContractorSortField.slaCompliance =>
          (a.slaComplianceRate ?? -1).compareTo(b.slaComplianceRate ?? -1),
        ContractorSortField.avgResolution =>
          (a.avgResolutionHours ?? double.infinity)
              .compareTo(b.avgResolutionHours ?? double.infinity),
        ContractorSortField.reworkRate =>
          (a.reworkRate ?? -1).compareTo(b.reworkRate ?? -1),
        ContractorSortField.overdue => a.overdueCount.compareTo(b.overdueCount),
      };
      if (cmp != 0) return cmp * asc;
      return a.companyName.compareTo(b.companyName);
    });
    return copy;
  }

  Future<void> load() async {
    final pid = selectedProjectId.value;
    if (pid == null) return;
    state.value = const Loading();
    final res = await _repo.getContractorAnalytics(
      pid,
      from: fromDate.value,
      to: toDate.value,
    );
    state.value = switch (res) {
      Ok(:final value) =>
        value.contractors.isEmpty ? const Empty() : Success(value),
      Err(:final failure) => Failure(failure),
    };
  }

  static String _isoDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}

/// A-ANL-01 — Contractor performance & SLA compliance (`FR-ANL-05`).
class AdminContractorAnalyticsPage
    extends GetView<AdminContractorAnalyticsController> {
  const AdminContractorAnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final isId = Localizations.localeOf(context).languageCode == 'id';

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(isId ? 'Performa kontraktor' : 'Contractor performance'),
        actions: [
          IconButton(
            tooltip: isId ? 'Muat ulang' : 'Refresh',
            icon: const Icon(LucideIcons.refreshCw),
            onPressed: controller.load,
          ),
        ],
      ),
      body: Obx(
        () => Column(
          children: [
            Padding(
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
                      for (final entry in <(String, String)>[
                        ('all', isId ? 'Semua waktu' : 'All time'),
                        ('7d', isId ? '7 hari' : '7d'),
                        ('30d', isId ? '30 hari' : '30d'),
                        ('90d', isId ? '90 hari' : '90d'),
                      ])
                        ChoiceChip(
                          label: Text(entry.$2),
                          selected: controller.datePreset.value == entry.$1,
                          onSelected: (_) => controller.setDatePreset(entry.$1),
                        ),
                      ActionChip(
                        avatar: const Icon(LucideIcons.calendarRange, size: 16),
                        label: Text(
                          controller.datePreset.value == 'custom' &&
                                  controller.fromDate.value != null
                              ? '${controller.fromDate.value} → ${controller.toDate.value}'
                              : (isId ? 'Rentang' : 'Range'),
                        ),
                        onPressed: () async {
                          final now = DateTime.now();
                          final picked = await showDateRangePicker(
                            context: context,
                            firstDate: DateTime(now.year - 3),
                            lastDate: now.add(const Duration(days: 365)),
                          );
                          if (picked != null) {
                            await controller.setCustomDateRange(
                              picked.start,
                              picked.end,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: controller.load,
                child: KStateView<ContractorsAnalytics>(
                  state: controller.state.value,
                  onRetry: controller.load,
                  emptyBuilder: (_) => EmptyState(
                    icon: LucideIcons.hardHat,
                    headline: isId
                        ? 'Belum ada data kontraktor'
                        : 'No contractor data yet',
                    message: isId
                        ? 'Data performa muncul setelah temuan ditugaskan ke perusahaan kontraktor.'
                        : 'Performance metrics appear once defects are assigned to contractor companies.',
                    actionLabel: controller.datePreset.value != 'all'
                        ? (isId ? 'Tampilkan semua waktu' : 'Show all time')
                        : null,
                    onAction: controller.datePreset.value != 'all'
                        ? () => controller.setDatePreset('all')
                        : null,
                  ),
                  builder: (context, data) {
                    final rows = controller.sorted(data.contractors);
                    return ListView(
                      padding: const EdgeInsets.all(KSpacing.s16),
                      children: [
                        if (data.asOf.isNotEmpty) ...[
                          Text(
                            isId ? 'Per ${data.asOf}' : 'As of ${data.asOf}',
                            style: type.caption
                                .copyWith(color: colors.textSecondary),
                          ),
                          const SizedBox(height: KSpacing.s8),
                        ],
                        Wrap(
                          spacing: KSpacing.s8,
                          runSpacing: KSpacing.s8,
                          children: [
                            _SortChip(
                              label: isId ? 'Ditugaskan' : 'Assigned',
                              field: ContractorSortField.assigned,
                            ),
                            _SortChip(
                              label: isId ? 'Kepatuhan SLA' : 'SLA compliance',
                              field: ContractorSortField.slaCompliance,
                            ),
                            _SortChip(
                              label: isId ? 'Rata-rata jam' : 'Avg repair',
                              field: ContractorSortField.avgResolution,
                            ),
                            _SortChip(
                              label: isId ? 'Penolakan' : 'Rework',
                              field: ContractorSortField.reworkRate,
                            ),
                            _SortChip(
                              label: isId ? 'Terlambat' : 'Overdue',
                              field: ContractorSortField.overdue,
                            ),
                          ],
                        ),
                        const SizedBox(height: KSpacing.s16),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            if (constraints.maxWidth >= 760) {
                              return _ContractorTable(
                                projectId: data.projectId,
                                rows: rows,
                                isId: isId,
                              );
                            }
                            return Column(
                              children: [
                                for (final c in rows) ...[
                                  _ContractorCard(
                                    projectId: data.projectId,
                                    item: c,
                                    isId: isId,
                                  ),
                                  const SizedBox(height: KSpacing.s12),
                                ],
                              ],
                            );
                          },
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SortChip extends GetView<AdminContractorAnalyticsController> {
  const _SortChip({required this.label, required this.field});

  final String label;
  final ContractorSortField field;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final active = controller.sortField.value == field;
      final dir = active
          ? (controller.sortAscending.value ? ' ↑' : ' ↓')
          : '';
      return ChoiceChip(
        label: Text('$label$dir'),
        selected: active,
        onSelected: (_) => controller.setSort(field),
      );
    });
  }
}

class _ContractorCard extends StatelessWidget {
  const _ContractorCard({
    required this.projectId,
    required this.item,
    required this.isId,
  });

  final String projectId;
  final ContractorPerf item;
  final bool isId;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final slaPct = item.slaComplianceRate != null
        ? '${(item.slaComplianceRate! * 100).round()}%'
        : '—';
    final avgHrs = item.avgResolutionHours != null
        ? '${item.avgResolutionHours!.toStringAsFixed(1)}h'
        : '—';
    final reworkPct = item.reworkRate != null
        ? '${(item.reworkRate! * 100).round()}%'
        : '—';

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: KRadii.mdAll,
        side: BorderSide(color: colors.divider),
      ),
      child: InkWell(
        borderRadius: KRadii.mdAll,
        onTap: () => Get.toNamed<void>(
          '${AdminRoutes.defects}?projectId=$projectId&assigneeCompanyId=${item.contractorCompanyId}',
        ),
        child: Padding(
          padding: const EdgeInsets.all(KSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.companyName,
                      style: type.h3.copyWith(color: colors.textPrimary),
                    ),
                  ),
                  if (item.overdueCount > 0)
                    StatusChip(
                      label: '${item.overdueCount} ${isId ? 'terlambat' : 'overdue'}',
                      icon: LucideIcons.alertTriangle,
                      tone: KStatusTone.danger,
                    ),
                ],
              ),
              const SizedBox(height: KSpacing.s12),
              if (item.slaComplianceRate != null) ...[
                KProgressRuler(
                  current: (item.slaComplianceRate!.clamp(0.0, 1.0) * 100)
                      .round(),
                  total: 100,
                  summaryLabel:
                      '${isId ? 'Kepatuhan SLA' : 'SLA compliance'} · $slaPct',
                  semanticsLabel:
                      '${item.companyName} ${isId ? 'kepatuhan SLA' : 'SLA compliance'}',
                  isOverdue: item.overdueCount > 0,
                ),
              ] else ...[
                Text(
                  isId
                      ? 'Belum cukup data selesai untuk menghitung kepatuhan SLA.'
                      : 'Not enough closed defects with deadlines to compute SLA compliance.',
                  style: type.caption.copyWith(color: colors.textSecondary),
                ),
              ],
              const SizedBox(height: KSpacing.s12),
              Wrap(
                spacing: KSpacing.s16,
                runSpacing: KSpacing.s8,
                children: [
                  _StatPair(
                    label: isId ? 'Ditugaskan' : 'Assigned',
                    value: '${item.assignedTotal}',
                  ),
                  _StatPair(
                    label: isId ? 'Terbuka' : 'Open',
                    value: '${item.openCount}',
                  ),
                  _StatPair(
                    label: isId ? 'Selesai' : 'Closed',
                    value: '${item.closedCount}',
                  ),
                  _StatPair(
                    label: isId ? 'Rata-rata perbaikan' : 'Avg repair',
                    value: avgHrs,
                  ),
                  _StatPair(
                    label: isId ? 'Tingkat penolakan' : 'Rework rate',
                    value: reworkPct,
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

class _StatPair extends StatelessWidget {
  const _StatPair({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: type.caption.copyWith(color: colors.textSecondary),
        ),
        Text(
          value,
          style: type.label.copyWith(
            color: colors.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _ContractorTable extends StatelessWidget {
  const _ContractorTable({
    required this.projectId,
    required this.rows,
    required this.isId,
  });

  final String projectId;
  final List<ContractorPerf> rows;
  final bool isId;

  @override
  Widget build(BuildContext context) {
    return KSection(
      title: isId
          ? 'Ringkasan kontraktor (${rows.length})'
          : 'Contractors (${rows.length})',
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              DataColumn(label: Text(isId ? 'Perusahaan' : 'Company')),
              DataColumn(
                numeric: true,
                label: Text(isId ? 'Tugas' : 'Assigned'),
              ),
              DataColumn(
                numeric: true,
                label: Text(isId ? 'Terbuka' : 'Open'),
              ),
              DataColumn(
                numeric: true,
                label: Text(isId ? 'Terlambat' : 'Overdue'),
              ),
              DataColumn(
                numeric: true,
                label: Text(isId ? 'SLA' : 'SLA %'),
              ),
              DataColumn(
                numeric: true,
                label: Text(isId ? 'Rata-rata' : 'Avg repair'),
              ),
              DataColumn(
                numeric: true,
                label: Text(isId ? 'Penolakan' : 'Rework %'),
              ),
            ],
            rows: [
              for (final c in rows)
                DataRow(
                  onSelectChanged: (_) => Get.toNamed<void>(
                    '${AdminRoutes.defects}?projectId=$projectId&assigneeCompanyId=${c.contractorCompanyId}',
                  ),
                  cells: [
                    DataCell(Text(c.companyName)),
                    DataCell(Text('${c.assignedTotal}')),
                    DataCell(Text('${c.openCount}')),
                    DataCell(Text('${c.overdueCount}')),
                    DataCell(
                      Text(
                        c.slaComplianceRate != null
                            ? '${(c.slaComplianceRate! * 100).round()}%'
                            : '—',
                      ),
                    ),
                    DataCell(
                      Text(
                        c.avgResolutionHours != null
                            ? '${c.avgResolutionHours!.toStringAsFixed(1)}h'
                            : '—',
                      ),
                    ),
                    DataCell(
                      Text(
                        c.reworkRate != null
                            ? '${(c.reworkRate! * 100).round()}%'
                            : '—',
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
