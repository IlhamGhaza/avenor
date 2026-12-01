import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/admin/admin_routes.dart';
import '../../../../design_system/components/empty_state.dart';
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

    return Obx(() {
      return RefreshIndicator(
        onRefresh: controller.load,
        child: KStateView<AnalyticsOverview>(
          state: controller.state.value,
          onRetry: controller.load,
          emptyBuilder: (_) => const EmptyState(
            icon: LucideIcons.building2,
            headline: 'Create your first project',
            message: 'Add a project in the Projects tab to see live metrics.',
          ),
          builder: (context, data) => ListView(
            padding: const EdgeInsets.all(KSpacing.s16),
            children: [
              if (controller.projects.length > 1) ...[
                DropdownButtonFormField<String>(
                  initialValue: controller.selectedProjectId.value,
                  decoration: const InputDecoration(labelText: 'Project'),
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
                const SizedBox(height: KSpacing.s16),
              ],
              if (data.asOf.isNotEmpty) ...[
                Text(
                  'As of ${data.asOf}',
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
                    childAspectRatio: 1.4,
                    children: [
                      _MetricTile(
                        label: 'Awaiting review',
                        value: data.inspectionsAwaitingReview,
                        onTap: () => Get.toNamed<void>(AdminRoutes.work),
                      ),
                      _MetricTile(
                        label: 'Scheduled inspections',
                        value: data.inspectionsScheduled,
                        onTap: () => Get.toNamed<void>(AdminRoutes.work),
                      ),
                      _MetricTile(
                        label: 'Completed inspections',
                        value: data.inspectionsCompleted,
                        onTap: () => Get.toNamed<void>(AdminRoutes.work),
                      ),
                      _MetricTile(
                        label: 'Critical defects',
                        value: data.openDefectsCritical,
                        toneColor: colors.dangerText,
                        onTap: () => Get.toNamed<void>(
                          '${AdminRoutes.defects}?severity=critical',
                        ),
                      ),
                      _MetricTile(
                        label: 'Overdue defects',
                        value: data.overdueDefects,
                        toneColor: colors.warningText,
                        onTap: () => Get.toNamed<void>(
                          '${AdminRoutes.defects}?overdue=true',
                        ),
                      ),
                      _MetricTile(
                        label: 'Open defects',
                        value: data.totalOpenDefects,
                        onTap: () => Get.toNamed<void>(AdminRoutes.defects),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: KSpacing.s16),
              KSection(
                title: 'Open defects by severity',
                children: [
                  _SeverityRow('Critical', data.openDefectsCritical),
                  _SeverityRow('Major', data.openDefectsMajor),
                  _SeverityRow('Minor', data.openDefectsMinor),
                  _SeverityRow('Cosmetic', data.openDefectsCosmetic),
                ],
              ),
            ],
          ),
        ),
      );
    });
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
