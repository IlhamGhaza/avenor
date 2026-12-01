import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/admin/admin_routes.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/security/permission_service.dart';
import '../../../../design_system/components/empty_state.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_effect_listener.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_state_view.dart';
import '../../../../design_system/components/k_text_field.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';
import '../../domain/entities/project_models.dart';
import 'admin_projects_controllers.dart';

class AdminProjectsView extends GetView<AdminProjectsController> {
  const AdminProjectsView({super.key});

  @override
  Widget build(BuildContext context) {
    final perms = Get.find<PermissionService>();
    final colors = context.kColors;
    final localeCode = Localizations.localeOf(context).languageCode;

    return KEffectListener(
      bus: controller.effects,
      messageMapper: (k) => FailureMessages.messageForContext(context, k),
      failureMapper: (f) => FailureMessages.forContext(context, f),
      child: Column(
        children: [
          if (perms.can('project.manage'))
            Padding(
              padding: const EdgeInsets.fromLTRB(
                KSpacing.s16,
                KSpacing.s12,
                KSpacing.s16,
                0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  KButton(
                    label: 'New project',
                    icon: LucideIcons.plus,
                    isCompact: true,
                    onPressed: () => _showCreateDialog(context),
                  ),
                ],
              ),
            ),
          Expanded(
            child: Obx(
              () => RefreshIndicator(
                onRefresh: controller.load,
                child: KStateView<List<Project>>(
                  state: controller.state.value,
                  onRetry: controller.load,
                  emptyBuilder: (_) => const EmptyState(
                    icon: LucideIcons.building2,
                    headline: 'No projects yet',
                    message: 'Create a project to set up buildings and units.',
                  ),
                  builder: (context, items) => ListView.builder(
                    padding: const EdgeInsets.all(KSpacing.s16),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final p = items[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: KSpacing.s8),
                        child: KSection(
                          title: p.code,
                          children: [
                            KListRow(
                              title: p.name,
                              supporting: p.address ?? p.status,
                              leading: Icon(
                                LucideIcons.building2,
                                color: colors.structural,
                              ),
                              trailing: Icon(
                                LucideIcons.chevronRight,
                                color: colors.textSecondary,
                              ),
                              onTap: () => Get.toNamed<void>('/admin/projects/${p.id}'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showCreateDialog(BuildContext context) async {
    final codeCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final addrCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New project'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KTextField(label: 'Code', controller: codeCtrl, hint: 'AUR-TWR'),
            const SizedBox(height: KSpacing.s12),
            KTextField(label: 'Name', controller: nameCtrl),
            const SizedBox(height: KSpacing.s12),
            KTextField(label: 'Address', controller: addrCtrl),
          ],
        ),
        actions: [
          KButton(
            label: 'Cancel',
            variant: KButtonVariant.tertiary,
            isCompact: true,
            onPressed: () => Navigator.pop(ctx),
          ),
          KButton(
            label: 'Create project',
            isCompact: true,
            onPressed: () {
              if (codeCtrl.text.trim().isEmpty || nameCtrl.text.trim().isEmpty) {
                return;
              }
              Navigator.pop(ctx);
              controller.createProject(
                code: codeCtrl.text,
                name: nameCtrl.text,
                address: addrCtrl.text,
              );
            },
          ),
        ],
      ),
    );
  }
}

class AdminProjectTreePage extends GetView<AdminProjectTreeController> {
  const AdminProjectTreePage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final perms = Get.find<PermissionService>();
    final localeCode = Localizations.localeOf(context).languageCode;

    return KEffectListener(
      bus: controller.effects,
      messageMapper: (k) => FailureMessages.messageForContext(context, k),
      failureMapper: (f) => FailureMessages.forContext(context, f),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          title: Obx(() => Text(controller.project.value?.name ?? 'Project')),
          actions: [
            if (perms.can('property.manage', controller.projectId))
              IconButton(
                tooltip: 'Bulk create units',
                icon: const Icon(LucideIcons.layers),
                onPressed: () => Get.toNamed<void>(
                  '/admin/projects/${controller.projectId}/units/bulk',
                ),
              ),
            if (perms.can('project.view', controller.projectId))
              IconButton(
                tooltip: 'Floor plans',
                icon: const Icon(LucideIcons.map),
                onPressed: () => Get.toNamed<void>(
                  '/admin/floor-plans/${controller.projectId}',
                ),
              ),
            if (perms.can('project.manage', controller.projectId))
              IconButton(
                tooltip: 'Project settings',
                icon: const Icon(LucideIcons.settings),
                onPressed: () => _showSettingsSheet(context),
              ),
          ],
        ),
        body: Obx(
          () => KStateView<List<Building>>(
            state: controller.state.value,
            onRetry: controller.load,
            emptyBuilder: (_) => EmptyState(
              icon: LucideIcons.building,
              headline: 'No buildings yet',
              message: 'Add a building to start building the property tree.',
              actionLabel: perms.can('property.manage', controller.projectId)
                  ? 'Add building'
                  : null,
              onAction: perms.can('property.manage', controller.projectId)
                  ? () => _showAddBuilding(context)
                  : null,
            ),
            builder: (context, buildings) => ListView(
              padding: const EdgeInsets.all(KSpacing.s16),
              children: [
                if (perms.can('property.manage', controller.projectId))
                  Wrap(
                    spacing: KSpacing.s8,
                    runSpacing: KSpacing.s8,
                    children: [
                      KButton(
                        label: 'Add building',
                        variant: KButtonVariant.secondary,
                        isCompact: true,
                        onPressed: () => _showAddBuilding(context),
                      ),
                      KButton(
                        label: 'Add unit type',
                        variant: KButtonVariant.secondary,
                        isCompact: true,
                        onPressed: () => _showAddUnitType(context),
                      ),
                      KButton(
                        label: 'Bulk create units',
                        isCompact: true,
                        onPressed: () => Get.toNamed<void>(
                          '/admin/projects/${controller.projectId}/units/bulk',
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: KSpacing.s16),
                for (final b in buildings) ...[
                  KSection(
                    title: b.name,
                    trailing: perms.can('property.manage', controller.projectId)
                        ? KButton(
                            label: 'Add floor',
                            variant: KButtonVariant.tertiary,
                            isCompact: true,
                            onPressed: () => _showAddFloor(context, b.id),
                          )
                        : null,
                    children: [
                      for (final f
                          in controller.floorsByBuilding[b.id] ?? const <Floor>[])
                        ExpansionTile(
                          title: Text('Floor ${f.label}'),
                          children: [
                            for (final u in controller.units
                                .where((u) => u.floorId == f.id))
                              KListRow(
                                title: u.code,
                                supporting: u.handoverStatus ?? u.status,
                                trailing: Icon(
                                  LucideIcons.chevronRight,
                                  color: colors.textSecondary,
                                ),
                                onTap: () => Get.toNamed<void>(
                                  AdminRoutes.unitDetail.replaceFirst(
                                    ':unitId',
                                    u.id,
                                  ),
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: KSpacing.s16),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showAddBuilding(BuildContext context) async {
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add building'),
        content: KTextField(label: 'Building name', controller: ctrl),
        actions: [
          KButton(
            label: 'Cancel',
            variant: KButtonVariant.tertiary,
            isCompact: true,
            onPressed: () => Navigator.pop(ctx),
          ),
          KButton(
            label: 'Add building',
            isCompact: true,
            onPressed: () {
              if (ctrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              controller.addBuilding(ctrl.text);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showAddFloor(BuildContext context, String buildingId) async {
    final labelCtrl = TextEditingController();
    final idxCtrl = TextEditingController(text: '1');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add floor'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KTextField(label: 'Floor label', controller: labelCtrl, hint: '12'),
            const SizedBox(height: KSpacing.s12),
            KTextField(
              label: 'Level index',
              controller: idxCtrl,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          KButton(
            label: 'Cancel',
            variant: KButtonVariant.tertiary,
            isCompact: true,
            onPressed: () => Navigator.pop(ctx),
          ),
          KButton(
            label: 'Add floor',
            isCompact: true,
            onPressed: () {
              final idx = int.tryParse(idxCtrl.text.trim()) ?? 1;
              if (labelCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              controller.addFloor(buildingId, labelCtrl.text, idx);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showAddUnitType(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final areaCtrl = TextEditingController(text: '45');
    final roomsCtrl = TextEditingController(
      text: 'Living room, Kitchen, Bedroom, Bathroom',
    );
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add unit type'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KTextField(label: 'Name', controller: nameCtrl, hint: 'Type 1BR'),
            const SizedBox(height: KSpacing.s12),
            KTextField(
              label: 'Area (sqm)',
              controller: areaCtrl,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: KSpacing.s12),
            KTextField(
              label: 'Rooms (comma-separated)',
              controller: roomsCtrl,
            ),
          ],
        ),
        actions: [
          KButton(
            label: 'Cancel',
            variant: KButtonVariant.tertiary,
            isCompact: true,
            onPressed: () => Navigator.pop(ctx),
          ),
          KButton(
            label: 'Create type',
            isCompact: true,
            onPressed: () {
              final area = double.tryParse(areaCtrl.text.trim()) ?? 45;
              final rooms = roomsCtrl.text
                  .split(',')
                  .map((s) => s.trim())
                  .where((s) => s.isNotEmpty)
                  .toList();
              if (nameCtrl.text.trim().isEmpty || rooms.isEmpty) return;
              Navigator.pop(ctx);
              controller.addUnitType(nameCtrl.text, area, rooms);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showSettingsSheet(BuildContext context) async {
    final current = controller.project.value?.settings ?? const ProjectSettings();
    var gallery = current.allowGalleryEvidence;
    var preserve = current.preserveOriginalEvidence;
    var pmClose = current.requirePmClose;
    var gps = current.gpsTaggingEnabled;
    var inspectorOwnerVis = current.allowInspectorOwnerVisibility;

    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(KSpacing.s16),
            shrinkWrap: true,
            children: [
              Text('Project settings', style: context.kType.h2),
              SwitchListTile(
                title: const Text('Allow gallery evidence'),
                value: gallery,
                onChanged: (v) => setState(() => gallery = v),
              ),
              SwitchListTile(
                title: const Text('Preserve original evidence'),
                value: preserve,
                onChanged: (v) => setState(() => preserve = v),
              ),
              SwitchListTile(
                title: const Text('Require PM close'),
                value: pmClose,
                onChanged: (v) => setState(() => pmClose = v),
              ),
              SwitchListTile(
                title: const Text('GPS tagging enabled'),
                value: gps,
                onChanged: (v) => setState(() => gps = v),
              ),
              SwitchListTile(
                title: const Text('Allow inspector owner visibility'),
                value: inspectorOwnerVis,
                onChanged: (v) => setState(() => inspectorOwnerVis = v),
              ),
              const SizedBox(height: KSpacing.s12),
              KButton(
                label: 'Save settings',
                onPressed: () {
                  Navigator.pop(ctx);
                  controller.updateSettings(
                    ProjectSettings(
                      allowGalleryEvidence: gallery,
                      preserveOriginalEvidence: preserve,
                      requirePmClose: pmClose,
                      gpsTaggingEnabled: gps,
                      allowInspectorOwnerVisibility: inspectorOwnerVis,
                      blockingSeverities: current.blockingSeverities,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AdminBulkUnitsPage extends GetView<AdminBulkUnitsController> {
  const AdminBulkUnitsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final floorFromCtrl = TextEditingController(text: '1');
    final floorToCtrl = TextEditingController(text: '5');
    final numFromCtrl = TextEditingController(text: '1');
    final numToCtrl = TextEditingController(text: '4');
    final patternCtrl = TextEditingController(text: 'A-{floor}{number}');
    final localeCode = Localizations.localeOf(context).languageCode;

    return KEffectListener(
      bus: controller.effects,
      messageMapper: (k) => FailureMessages.messageForContext(context, k),
      failureMapper: (f) => FailureMessages.forContext(context, f),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(title: const Text('Bulk create units')),
        body: ListView(
          padding: const EdgeInsets.all(KSpacing.s16),
          children: [
            Obx(
              () => DropdownButtonFormField<String>(
                initialValue: controller.selectedBuildingId.value,
                decoration: const InputDecoration(labelText: 'Building'),
                items: [
                  for (final b in controller.buildings)
                    DropdownMenuItem(value: b.id, child: Text(b.name)),
                ],
                onChanged: (v) => controller.selectedBuildingId.value = v,
              ),
            ),
            const SizedBox(height: KSpacing.s12),
            Obx(
              () => DropdownButtonFormField<String>(
                initialValue: controller.selectedUnitTypeId.value,
                decoration: const InputDecoration(labelText: 'Unit type'),
                items: [
                  for (final ut in controller.unitTypes)
                    DropdownMenuItem(value: ut.id, child: Text(ut.name)),
                ],
                onChanged: (v) => controller.selectedUnitTypeId.value = v,
              ),
            ),
            const SizedBox(height: KSpacing.s12),
            Row(
              children: [
                Expanded(
                  child: KTextField(
                    label: 'Floor from',
                    controller: floorFromCtrl,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: KSpacing.s12),
                Expanded(
                  child: KTextField(
                    label: 'Floor to',
                    controller: floorToCtrl,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: KSpacing.s12),
            Row(
              children: [
                Expanded(
                  child: KTextField(
                    label: 'Unit from',
                    controller: numFromCtrl,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: KSpacing.s12),
                Expanded(
                  child: KTextField(
                    label: 'Unit to',
                    controller: numToCtrl,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: KSpacing.s12),
            KTextField(label: 'Code pattern', controller: patternCtrl),
            const SizedBox(height: KSpacing.s16),
            Obx(
              () => Row(
                children: [
                  Expanded(
                    child: KButton(
                      label: 'Preview units',
                      variant: KButtonVariant.secondary,
                      isLoading: controller.isLoading.value,
                      onPressed: () => controller.runBulk(
                        dryRun: true,
                        floorFrom: int.tryParse(floorFromCtrl.text) ?? 1,
                        floorTo: int.tryParse(floorToCtrl.text) ?? 5,
                        numberFrom: int.tryParse(numFromCtrl.text) ?? 1,
                        numberTo: int.tryParse(numToCtrl.text) ?? 4,
                        codePattern: patternCtrl.text,
                      ),
                    ),
                  ),
                  const SizedBox(width: KSpacing.s12),
                  Expanded(
                    child: KButton(
                      label: 'Create units',
                      isLoading: controller.isLoading.value,
                      onPressed: () => controller.runBulk(
                        dryRun: false,
                        floorFrom: int.tryParse(floorFromCtrl.text) ?? 1,
                        floorTo: int.tryParse(floorToCtrl.text) ?? 5,
                        numberFrom: int.tryParse(numFromCtrl.text) ?? 1,
                        numberTo: int.tryParse(numToCtrl.text) ?? 4,
                        codePattern: patternCtrl.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: KSpacing.s16),
            Obx(() {
              if (controller.previewResults.isEmpty) {
                return const SizedBox.shrink();
              }
              return KSection(
                title: 'Results (${controller.previewResults.length})',
                children: [
                  for (final r in controller.previewResults)
                    KListRow(
                      title: r.code,
                      supporting: r.error ?? r.status,
                    ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

class AdminSlaPage extends GetView<AdminSlaController> {
  const AdminSlaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final localeCode = Localizations.localeOf(context).languageCode;

    return KEffectListener(
      bus: controller.effects,
      messageMapper: (k) => FailureMessages.messageForContext(context, k),
      failureMapper: (f) => FailureMessages.forContext(context, f),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(title: const Text('SLA settings')),
        body: Obx(
          () => KStateView<List<SlaPolicy>>(
            state: controller.state.value,
            onRetry: () {
              final pid = controller.selectedProjectId.value;
              if (pid != null) controller.loadSla(pid);
            },
            emptyBuilder: (_) => const EmptyState(
              icon: LucideIcons.clock,
              headline: 'No SLA policies',
              message: 'Create a project first to configure SLA.',
            ),
            builder: (context, _) => ListView(
              padding: const EdgeInsets.all(KSpacing.s16),
              children: [
                if (controller.projects.length > 1) ...[
                  DropdownButtonFormField<String>(
                    initialValue: controller.selectedProjectId.value,
                    decoration: const InputDecoration(labelText: 'Project'),
                    items: [
                      for (final p in controller.projects)
                        DropdownMenuItem(value: p.id, child: Text(p.name)),
                    ],
                    onChanged: (v) {
                      if (v != null) controller.loadSla(v);
                    },
                  ),
                  const SizedBox(height: KSpacing.s16),
                ],
                KSection(
                  title: 'Response deadlines (calendar hours)',
                  children: [
                    for (final p in controller.policies)
                      Padding(
                        padding: const EdgeInsets.all(KSpacing.s16),
                        child: KTextField(
                          label: '${p.severity} (hours)',
                          controller: TextEditingController(text: '${p.hours}'),
                          keyboardType: TextInputType.number,
                          onChanged: (v) {
                            final parsed = int.tryParse(v);
                            if (parsed != null) {
                              controller.updateHours(p.severity, parsed);
                            }
                          },
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: KSpacing.s24),
                KButton(
                  label: 'Save SLA',
                  isLoading: controller.isSaving.value,
                  onPressed: controller.save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
