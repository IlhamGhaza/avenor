import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/admin/admin_routes.dart';
import '../../../../design_system/components/empty_state.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_state_view.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';
import '../../domain/entities/project_models.dart';
import 'admin_projects_controllers.dart';

class AdminOverviewView extends GetView<AdminOverviewController> {
  const AdminOverviewView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final isId = Localizations.localeOf(context).languageCode == 'id';

    return Obx(() {
      return RefreshIndicator(
        onRefresh: controller.load,
        child: KStateView<AnalyticsOverview>(
          state: controller.state.value,
          onRetry: controller.load,
          emptyBuilder: (_) => EmptyState(
            icon: LucideIcons.building2,
            headline: isId
                ? 'Buat proyek pertama Anda'
                : 'Create your first project',
            message: isId
                ? 'Tambahkan proyek di tab Proyek untuk melihat metrik langsung.'
                : 'Add a project in the Projects tab to see live metrics.',
          ),
          builder: (context, data) {
            final pid = controller.selectedProjectId.value ?? '';
            final pidQuery = pid.isNotEmpty ? 'projectId=$pid&' : '';

            return ListView(
              padding: const EdgeInsets.all(KSpacing.s16),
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
                _OverviewFilterBar(isId: isId),
                const SizedBox(height: KSpacing.s12),
                if (data.asOf.isNotEmpty) ...[
                  Text(
                    isId ? 'Per ${data.asOf}' : 'As of ${data.asOf}',
                    style: type.caption.copyWith(color: colors.textSecondary),
                  ),
                  const SizedBox(height: KSpacing.s12),
                ],
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth >= 600 ? 3 : 2;
                    return GridView.count(
                      crossAxisCount: cols,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: KSpacing.s12,
                      crossAxisSpacing: KSpacing.s12,
                      childAspectRatio: 1.35,
                      children: [
                        _MetricTile(
                          label: isId ? 'Menunggu tinjauan' : 'Awaiting review',
                          value: data.inspectionsAwaitingReview,
                          onTap: () => Get.toNamed<void>(AdminRoutes.work),
                        ),
                        _MetricTile(
                          label: isId
                              ? 'Inspeksi terjadwal'
                              : 'Scheduled inspections',
                          value: data.inspectionsScheduled,
                          onTap: () => Get.toNamed<void>(AdminRoutes.work),
                        ),
                        _MetricTile(
                          label: isId
                              ? 'Inspeksi selesai'
                              : 'Completed inspections',
                          value: data.inspectionsCompleted,
                          onTap: () => Get.toNamed<void>(AdminRoutes.work),
                        ),
                        _MetricTile(
                          label: isId ? 'Temuan kritis' : 'Critical defects',
                          value: data.openDefectsCritical,
                          toneColor: colors.dangerText,
                          onTap: () => Get.toNamed<void>(
                            '${AdminRoutes.defects}?${pidQuery}severity=critical',
                          ),
                        ),
                        _MetricTile(
                          label: isId ? 'Temuan terlambat' : 'Overdue defects',
                          value: data.overdueDefects,
                          toneColor: colors.warningText,
                          onTap: () => Get.toNamed<void>(
                            '${AdminRoutes.defects}?${pidQuery}overdue=true',
                          ),
                        ),
                        _MetricTile(
                          label: isId ? 'Temuan terbuka' : 'Open defects',
                          value: data.totalOpenDefects,
                          onTap: () => Get.toNamed<void>(
                            pid.isNotEmpty
                                ? '${AdminRoutes.defects}?projectId=$pid'
                                : AdminRoutes.defects,
                          ),
                        ),
                        _MetricTile(
                          label: isId
                              ? 'Siap serah terima'
                              : 'Ready for handover',
                          value: data.readyForHandover,
                          toneColor: colors.successText,
                          onTap: () => Get.toNamed<void>(AdminRoutes.handover),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: KSpacing.s16),
                KSection(
                  title: isId ? 'Analitik lanjutan' : 'Analytics',
                  children: [
                    KListRow(
                      title: isId
                          ? 'Performa kontraktor & SLA'
                          : 'Contractor performance & SLA',
                      supporting: isId
                          ? 'Rata-rata perbaikan, tingkat penolakan, kepatuhan SLA'
                          : 'Average repair time, rework rate, SLA compliance',
                      leading: Icon(
                        LucideIcons.barChart3,
                        color: colors.structural,
                      ),
                      trailing: Icon(
                        LucideIcons.chevronRight,
                        color: colors.textSecondary,
                      ),
                      onTap: () => Get.toNamed<void>(
                        AdminRoutes.contractorAnalytics,
                        arguments: pid,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: KSpacing.s16),
                KSection(
                  title: isId
                      ? 'Temuan terbuka per tingkat keparahan'
                      : 'Open defects by severity',
                  children: [
                    _SeverityRow(
                      isId ? 'Kritis' : 'Critical',
                      data.openDefectsCritical,
                    ),
                    _SeverityRow(
                      isId ? 'Mayor' : 'Major',
                      data.openDefectsMajor,
                    ),
                    _SeverityRow(
                      isId ? 'Minor' : 'Minor',
                      data.openDefectsMinor,
                    ),
                    _SeverityRow(
                      isId ? 'Kosmetik' : 'Cosmetic',
                      data.openDefectsCosmetic,
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      );
    });
  }
}

class _OverviewFilterBar extends GetView<AdminOverviewController> {
  const _OverviewFilterBar({required this.isId});

  final bool isId;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (controller.buildings.isNotEmpty) ...[
            DropdownButtonFormField<String?>(
              initialValue: controller.selectedBuildingId.value,
              decoration: InputDecoration(
                labelText: isId ? 'Gedung' : 'Building',
              ),
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text(isId ? 'Semua gedung' : 'All buildings'),
                ),
                for (final b in controller.buildings)
                  DropdownMenuItem<String?>(
                    value: b.id,
                    child: Text(b.name),
                  ),
              ],
              onChanged: controller.selectBuilding,
            ),
            const SizedBox(height: KSpacing.s12),
          ],
          Wrap(
            spacing: KSpacing.s8,
            runSpacing: KSpacing.s8,
            crossAxisAlignment: WrapCrossAlignment.center,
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
                      : (isId ? 'Rentang tanggal' : 'Date range'),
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
              if (controller.hasActiveFilters)
                KButton(
                  label: isId ? 'Reset' : 'Clear',
                  variant: KButtonVariant.tertiary,
                  isCompact: true,
                  onPressed: controller.clearFilters,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.onTap,
    this.toneColor,
  });

  final String label;
  final int value;
  final VoidCallback onTap;
  final Color? toneColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: KRadii.mdAll,
        side: BorderSide(color: colors.divider),
      ),
      child: InkWell(
        borderRadius: KRadii.mdAll,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(KSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$value',
                style: type.metric.copyWith(
                  color: toneColor ?? colors.textPrimary,
                ),
              ),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: type.body.copyWith(color: colors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SeverityRow extends StatelessWidget {
  const _SeverityRow(this.label, this.count);
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: KSpacing.s16,
        vertical: KSpacing.s12,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: type.bodyLarge.copyWith(color: colors.textPrimary)),
          Text(
            '$count',
            style: type.label.copyWith(
              color: colors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
