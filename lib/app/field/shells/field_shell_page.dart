import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/security/permission_service.dart';
import '../../../core/security/session_service.dart';
import '../../../design_system/components/empty_state.dart';
import '../../../design_system/layout/adaptive_scaffold.dart';
import '../../../design_system/tokens/k_colors.dart';
import '../../../design_system/tokens/k_spacing.dart';
import '../../../design_system/tokens/k_typography.dart';
import '../../../features/authentication/presentation/shared/more_controller.dart';
import '../../../features/authentication/presentation/shared/more_page.dart';
import '../field_routes.dart';

class FieldShellController extends GetxController {
  FieldShellController(this._permissions);

  final PermissionService _permissions;

  final selectedTab = 0.obs;
  late final Rx<FieldShellKind> activeShell;

  @override
  void onInit() {
    super.onInit();
    activeShell = _permissions.resolveFieldShell().obs;
  }

  void switchShell(FieldShellKind kind) {
    activeShell.value = kind;
    selectedTab.value = 0;
  }
}

class FieldShellPage extends GetView<FieldShellController> {
  const FieldShellPage({
    super.key,
    this.inspectorTodayBuilder,
    this.inspectorUnitsBuilder,
    this.inspectorVerifyBuilder,
    this.contractorTasksBuilder,
    this.ownerMyUnitBuilder,
    this.ownerDefectsBuilder,
    this.ownerDocumentsBuilder,
    this.inboxBuilder,
  });

  final WidgetBuilder? inspectorTodayBuilder;
  final WidgetBuilder? inspectorUnitsBuilder;
  final WidgetBuilder? inspectorVerifyBuilder;
  final WidgetBuilder? contractorTasksBuilder;
  final WidgetBuilder? ownerMyUnitBuilder;
  final WidgetBuilder? ownerDefectsBuilder;
  final WidgetBuilder? ownerDocumentsBuilder;
  final WidgetBuilder? inboxBuilder;

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionService>();
    final perms = Get.find<PermissionService>();
    final localeCode = Localizations.localeOf(context).languageCode;

    return Obx(() {
      final shell = controller.activeShell.value;
      final destinations = _destinationsFor(shell, localeCode);
      final idx = controller.selectedTab.value.clamp(0, destinations.length - 1);

      final showQrFab =
          shell == FieldShellKind.inspector && (idx == 0 || idx == 1);
      final isCompact = MediaQuery.sizeOf(context).width < 600;

      return AdaptiveScaffold(
        appBar: AppBar(
          title: Text(destinations[idx].label),
        ),
        banner: session.isOfflineSession.value
            ? _OfflineBanner(localeCode: localeCode)
            : null,
        floatingActionButton: showQrFab && isCompact
            ? FloatingActionButton.extended(
                onPressed: () => Get.toNamed<void>(FieldRoutes.qrScan),
                icon: const Icon(LucideIcons.scanLine),
                label: Text(localeCode == 'id' ? 'Pindai QR' : 'Scan unit'),
              )
            : null,
        destinations: destinations,
        selectedIndex: idx,
        onDestinationSelected: (v) => controller.selectedTab.value = v,
        body: _bodyFor(context, shell, idx, perms, localeCode),
      );
    });
  }

  List<AdaptiveDestination> _destinationsFor(
    FieldShellKind shell,
    String localeCode,
  ) {
    final isId = localeCode == 'id';
    return switch (shell) {
      FieldShellKind.inspector => [
          AdaptiveDestination(
            icon: LucideIcons.calendarCheck,
            selectedIcon: LucideIcons.calendarCheck,
            label: isId ? 'Hari ini' : 'Today',
          ),
          AdaptiveDestination(
            icon: LucideIcons.building2,
            selectedIcon: LucideIcons.building2,
            label: 'Units',
          ),
          AdaptiveDestination(
            icon: LucideIcons.badgeCheck,
            selectedIcon: LucideIcons.badgeCheck,
            label: isId ? 'Verifikasi' : 'Verify',
          ),
          AdaptiveDestination(
            icon: LucideIcons.bell,
            selectedIcon: LucideIcons.bell,
            label: isId ? 'Kotak masuk' : 'Inbox',
          ),
          AdaptiveDestination(
            icon: LucideIcons.menu,
            selectedIcon: LucideIcons.menu,
            label: isId ? 'Lainnya' : 'More',
          ),
        ],
      FieldShellKind.contractor => [
          AdaptiveDestination(
            icon: LucideIcons.wrench,
            selectedIcon: LucideIcons.wrench,
            label: isId ? 'Tugas' : 'Tasks',
          ),
          AdaptiveDestination(
            icon: LucideIcons.building2,
            selectedIcon: LucideIcons.building2,
            label: 'Units',
          ),
          AdaptiveDestination(
            icon: LucideIcons.bell,
            selectedIcon: LucideIcons.bell,
            label: isId ? 'Kotak masuk' : 'Inbox',
          ),
          AdaptiveDestination(
            icon: LucideIcons.menu,
            selectedIcon: LucideIcons.menu,
            label: isId ? 'Lainnya' : 'More',
          ),
        ],
      FieldShellKind.owner => [
          AdaptiveDestination(
            icon: LucideIcons.home,
            selectedIcon: LucideIcons.home,
            label: isId ? 'Unit saya' : 'My unit',
          ),
          AdaptiveDestination(
            icon: LucideIcons.listChecks,
            selectedIcon: LucideIcons.listChecks,
            label: isId ? 'Temuan' : 'Defects',
          ),
          AdaptiveDestination(
            icon: LucideIcons.fileText,
            selectedIcon: LucideIcons.fileText,
            label: isId ? 'Dokumen' : 'Documents',
          ),
          AdaptiveDestination(
            icon: LucideIcons.menu,
            selectedIcon: LucideIcons.menu,
            label: isId ? 'Lainnya' : 'More',
          ),
        ],
    };
  }

  Widget _bodyFor(
    BuildContext context,
    FieldShellKind shell,
    int index,
    PermissionService perms,
    String localeCode,
  ) {
    final moreIndex = _destinationsFor(shell, localeCode).length - 1;
    if (index == moreIndex) {
      final available = perms.availableFieldShells();
      return MorePage(
        syncCenterRoute: FieldRoutes.syncCenter,
        extraSections: [
          if (available.length > 1)
            _RoleSwitchTile(
              available: available,
              current: shell,
              onSelect: controller.switchShell,
            ),
        ],
      );
    }

    return switch (shell) {
      FieldShellKind.inspector => switch (index) {
          0 => inspectorTodayBuilder?.call(context) ??
              const EmptyState(
                icon: LucideIcons.calendarCheck,
                headline: 'Today',
                message: 'No inspections scheduled today.',
              ),
          1 => inspectorUnitsBuilder?.call(context) ??
              const EmptyState(
                icon: LucideIcons.building2,
                headline: 'Units',
                message: 'No units cached yet.',
              ),
          2 => inspectorVerifyBuilder?.call(context) ??
              const EmptyState(
                icon: LucideIcons.badgeCheck,
                headline: 'Nothing to verify',
                message: 'Repairs ready for verification will appear here.',
              ),
          _ => inboxBuilder?.call(context) ??
              const EmptyState(
                icon: LucideIcons.bell,
                headline: 'No notifications yet',
                message: 'Assignments and updates will appear here.',
              ),
        },
      FieldShellKind.contractor => switch (index) {
          0 => contractorTasksBuilder?.call(context) ??
              const EmptyState(
                icon: LucideIcons.wrench,
                headline: 'No repair tasks assigned to you',
                message: 'Assigned repairs will appear here.',
              ),
          1 => inspectorUnitsBuilder?.call(context) ??
              const EmptyState(
                icon: LucideIcons.building2,
                headline: 'Units',
                message: 'Units with assigned defects will appear here.',
              ),
          _ => inboxBuilder?.call(context) ??
              const EmptyState(
                icon: LucideIcons.bell,
                headline: 'No notifications yet',
                message: 'Assignments and updates will appear here.',
              ),
        },
      FieldShellKind.owner => switch (index) {
          0 => ownerMyUnitBuilder?.call(context) ??
              const EmptyState(
                icon: LucideIcons.home,
                headline: 'My unit',
                message: 'Your unit status will appear here.',
              ),
          1 => ownerDefectsBuilder?.call(context) ??
              const EmptyState(
                icon: LucideIcons.listChecks,
                headline: 'Defects',
                message: 'Owner-visible defects will appear here.',
              ),
          _ => ownerDocumentsBuilder?.call(context) ??
              const EmptyState(
                icon: LucideIcons.fileText,
                headline: 'Documents',
                message: 'Handover and inspection PDFs will appear here.',
              ),
        },
    };
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.localeCode});
  final String localeCode;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    return Material(
      color: colors.surfaceSecondary,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: KSpacing.s16,
          vertical: KSpacing.s8,
        ),
        child: Row(
          children: [
            Icon(LucideIcons.wifiOff, size: 16, color: colors.textSecondary),
            const SizedBox(width: KSpacing.s8),
            Expanded(
              child: Text(
                localeCode == 'id'
                    ? 'Anda sedang offline. Menampilkan data tersimpan di ponsel ini.'
                    : "You're offline. Showing data saved on this phone.",
                style: type.caption.copyWith(color: colors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleSwitchTile extends StatelessWidget {
  const _RoleSwitchTile({
    required this.available,
    required this.current,
    required this.onSelect,
  });

  final List<FieldShellKind> available;
  final FieldShellKind current;
  final ValueChanged<FieldShellKind> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    return Container(
      padding: const EdgeInsets.all(KSpacing.s16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: KRadii.mdAll,
        border: Border.all(color: colors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Role view', style: type.label.copyWith(color: colors.textPrimary)),
          const SizedBox(height: KSpacing.s8),
          Wrap(
            spacing: KSpacing.s8,
            children: [
              for (final kind in available)
                ChoiceChip(
                  label: Text(kind.name),
                  selected: kind == current,
                  onSelected: (_) => onSelect(kind),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class FieldShellBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => FieldShellController(Get.find<PermissionService>()));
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
