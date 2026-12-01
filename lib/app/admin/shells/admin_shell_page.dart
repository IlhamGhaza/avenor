import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/security/permission_service.dart';
import '../../../design_system/components/empty_state.dart';
import '../../../design_system/components/k_list_row.dart';
import '../../../design_system/components/k_section.dart';
import '../../../design_system/layout/adaptive_scaffold.dart';
import '../../../design_system/tokens/k_colors.dart';
import '../../../features/authentication/presentation/shared/more_controller.dart';
import '../../../features/authentication/presentation/shared/more_page.dart';
import '../admin_routes.dart';

class AdminShellController extends GetxController {
  final selectedTab = 0.obs;
}

class AdminShellPage extends GetView<AdminShellController> {
  const AdminShellPage({
    super.key,
    this.overviewBuilder,
    this.projectsBuilder,
    this.workBuilder,
    this.handoverBuilder,
  });

  final WidgetBuilder? overviewBuilder;
  final WidgetBuilder? projectsBuilder;
  final WidgetBuilder? workBuilder;
  final WidgetBuilder? handoverBuilder;

  @override
  Widget build(BuildContext context) {
    final perms = Get.find<PermissionService>();
    final colors = context.kColors;
    final localeCode = Localizations.localeOf(context).languageCode;
    final isId = localeCode == 'id';

    final destinations = [
      AdaptiveDestination(
        icon: LucideIcons.layoutDashboard,
        selectedIcon: LucideIcons.layoutDashboard,
        label: isId ? 'Ringkasan' : 'Overview',
      ),
      AdaptiveDestination(
        icon: LucideIcons.building2,
        selectedIcon: LucideIcons.building2,
        label: isId ? 'Proyek' : 'Projects',
      ),
      AdaptiveDestination(
        icon: LucideIcons.clipboardList,
        selectedIcon: LucideIcons.clipboardList,
        label: isId ? 'Pekerjaan' : 'Work',
      ),
      AdaptiveDestination(
        icon: LucideIcons.keyRound,
        selectedIcon: LucideIcons.keyRound,
        label: isId ? 'Serah terima' : 'Handover',
      ),
      AdaptiveDestination(
        icon: LucideIcons.menu,
        selectedIcon: LucideIcons.menu,
        label: isId ? 'Lainnya' : 'More',
      ),
    ];

    return Obx(() {
      final idx = controller.selectedTab.value.clamp(0, destinations.length - 1);
      return AdaptiveScaffold(
        appBar: AppBar(
          title: Text(destinations[idx].label),
          actions: [
            IconButton(
              tooltip: isId ? 'Kotak masuk' : 'Inbox',
              icon: const Icon(LucideIcons.bell),
              onPressed: () => Get.toNamed<void>(AdminRoutes.inbox),
            ),
          ],
        ),
        destinations: destinations,
        selectedIndex: idx,
        onDestinationSelected: (v) => controller.selectedTab.value = v,
        body: switch (idx) {
          0 => overviewBuilder?.call(context) ??
              const EmptyState(
                icon: LucideIcons.layoutDashboard,
                headline: 'Overview',
                message: 'Project metrics will appear here.',
              ),
          1 => projectsBuilder?.call(context) ??
              const EmptyState(
                icon: LucideIcons.building2,
                headline: 'Projects',
                message: 'Create your first project.',
              ),
          2 => workBuilder?.call(context) ??
              const EmptyState(
                icon: LucideIcons.clipboardList,
                headline: 'Work',
                message: 'Inspections and defects will appear here.',
              ),
          3 => handoverBuilder?.call(context) ??
              const EmptyState(
                icon: LucideIcons.keyRound,
                headline: 'Handover',
                message: 'Units ready for handover will appear here.',
              ),
          _ => MorePage(
              extraSections: [
                KSection(
                  title: isId ? 'Administrasi' : 'Administration',
                  children: [
                    if (perms.can('project.view'))
                      KListRow(
                        title: isId ? 'Templat inspeksi' : 'Templates',
                        leading: Icon(LucideIcons.fileSpreadsheet, color: colors.structural),
                        trailing: Icon(LucideIcons.chevronRight, color: colors.textSecondary),
                        onTap: () => Get.toNamed<void>(AdminRoutes.templates),
                      ),
                    if (perms.can('sla.manage') || perms.can('project.view'))
                      KListRow(
                        title: 'SLA',
                        leading: Icon(LucideIcons.clock, color: colors.structural),
                        trailing: Icon(LucideIcons.chevronRight, color: colors.textSecondary),
                        onTap: () => Get.toNamed<void>(AdminRoutes.sla),
                      ),
                    if (perms.can('member.manage') || perms.can('project.member.manage'))
                      KListRow(
                        title: isId ? 'Anggota' : 'Members',
                        leading: Icon(LucideIcons.users, color: colors.structural),
                        trailing: Icon(LucideIcons.chevronRight, color: colors.textSecondary),
                        onTap: () => Get.toNamed<void>(AdminRoutes.members),
                      ),
                    if (perms.can('project.member.manage'))
                      KListRow(
                        title: isId ? 'Perusahaan kontraktor' : 'Contractor companies',
                        leading: Icon(LucideIcons.hardHat, color: colors.structural),
                        trailing: Icon(LucideIcons.chevronRight, color: colors.textSecondary),
                        onTap: () => Get.toNamed<void>(AdminRoutes.contractors),
                      ),
                    if (perms.can('analytics.view'))
                      KListRow(
                        title: isId ? 'Performa kontraktor' : 'Contractor performance',
                        leading: Icon(LucideIcons.barChart3, color: colors.structural),
                        trailing: Icon(LucideIcons.chevronRight, color: colors.textSecondary),
                        onTap: () => Get.toNamed<void>(AdminRoutes.contractorAnalytics),
                      ),
                    if (perms.can('audit.view'))
                      KListRow(
                        title: isId ? 'Log audit' : 'Audit log',
                        leading: Icon(LucideIcons.scrollText, color: colors.structural),
                        trailing: Icon(LucideIcons.chevronRight, color: colors.textSecondary),
                        onTap: () => Get.toNamed<void>(AdminRoutes.audit),
                      ),
                    if (perms.can('member.manage'))
                      KListRow(
                        title: isId ? 'Pengaturan organisasi' : 'Organization settings',
                        leading: Icon(LucideIcons.building, color: colors.structural),
                        trailing: Icon(LucideIcons.chevronRight, color: colors.textSecondary),
                        onTap: () => Get.toNamed<void>(AdminRoutes.orgSettings),
                      ),
                  ],
                ),
              ],
            ),
        },
      );
    });
  }
}

class AdminShellBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AdminShellController());
    Get.lazyPut(
      () => MoreController(
        session: Get.find(),
        permissions: Get.find(),
        preferences: Get.find(),
        config: Get.find(),
        dbManager: Get.find(),
      ),
    );
  }
}
