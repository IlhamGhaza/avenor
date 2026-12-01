import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/admin/admin_routes.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/domain/ui_effect.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/security/permission_service.dart';
import '../../../../core/utils/id_gen.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_effect_listener.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_state_view.dart';
import '../../../../design_system/components/k_text_field.dart';
import '../../../../design_system/components/k_title_block.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../domain/entities/project_models.dart';
import '../../domain/repositories/project_repository.dart';

class AdminUnitDetailController extends GetxController {
  AdminUnitDetailController(this._repo, this.unitId);
  final ProjectRepository _repo;
  final String unitId;

  final state = Rx<ViewState<PropertyUnit>>(const Loading());
  final rooms = <Room>[].obs;
  final effects = UiEffectBus();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    state.value = const Loading();
    final uRes = await _repo.getUnit(unitId);
    final rRes = await _repo.listRooms(unitId);
    if (rRes case Ok(:final value)) rooms.assignAll(value);
    state.value = switch (uRes) {
      Ok(:final value) => Success(value),
      Err(:final failure) => Failure(failure),
    };
  }

  Future<void> addRoom(String name) async {
    final next = [
      ...rooms,
      Room(id: IdGen.v7(), unitId: unitId, name: name.trim(), sortOrder: rooms.length + 1),
    ];
    final res = await _repo.replaceRooms(unitId, next);
    switch (res) {
      case Ok(:final value):
        rooms.assignAll(value);
        effects.emit(const ShowMessage(MessageKey.savedOnPhone));
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  Future<void> inviteOwner(String email, String name) async {
    final res = await _repo.inviteUnitOwner(
      unitId: unitId,
      email: email,
      name: name,
    );
    switch (res) {
      case Ok():
        effects.emit(const ShowMessage(MessageKey.savedOnPhone));
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  @override
  void onClose() {
    effects.dispose();
    super.onClose();
  }
}

class AdminUnitDetailPage extends GetView<AdminUnitDetailController> {
  const AdminUnitDetailPage({super.key});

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
        appBar: AppBar(title: const Text('Unit')),
        body: Obx(
          () => KStateView<PropertyUnit>(
            state: controller.state.value,
            onRetry: controller.load,
            builder: (context, unit) => ListView(
              padding: const EdgeInsets.all(KSpacing.s16),
              children: [
                KTitleBlock(
                  code: unit.code,
                  locationLine: [
                    if (unit.buildingName != null) unit.buildingName!,
                    if (unit.floorLabel != null) 'Floor ${unit.floorLabel}',
                  ].join(', '),
                ),
                const SizedBox(height: KSpacing.s16),
                KSection(
                  title: 'Rooms',
                  trailing: perms.can('property.manage', unit.projectId)
                      ? KButton(
                          label: 'Add room',
                          variant: KButtonVariant.tertiary,
                          isCompact: true,
                          onPressed: () => _showAddRoom(context),
                        )
                      : null,
                  children: [
                    for (final r in controller.rooms)
                      KListRow(
                        title: r.name,
                        leading: Icon(LucideIcons.doorOpen, color: colors.structural),
                      ),
                  ],
                ),
                const SizedBox(height: KSpacing.s16),
                if (perms.can('property.manage', unit.projectId)) ...[
                  KButton(
                    label: 'Unit QR code',
                    icon: LucideIcons.qrCode,
                    variant: KButtonVariant.secondary,
                    onPressed: () => Get.toNamed<void>(
                      AdminRoutes.unitQr.replaceFirst(':unitId', unit.id),
                    ),
                  ),
                  const SizedBox(height: KSpacing.s12),
                ],
                KButton(
                  label: localeCode == 'id' ? 'Serah terima unit' : 'Unit handover',
                  icon: LucideIcons.keyRound,
                  variant: KButtonVariant.secondary,
                  onPressed: () => Get.toNamed<void>(
                    AdminRoutes.handoverDetail.replaceFirst(':unitId', unit.id),
                  ),
                ),
                const SizedBox(height: KSpacing.s12),
                if (perms.can('unit.owner.manage', unit.projectId))
                  KButton(
                    label: 'Invite unit owner',
                    variant: KButtonVariant.secondary,
                    onPressed: () => _showInviteOwner(context),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showAddRoom(BuildContext context) async {
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add room'),
        content: KTextField(label: 'Room name', controller: ctrl),
        actions: [
          KButton(
            label: 'Cancel',
            variant: KButtonVariant.tertiary,
            isCompact: true,
            onPressed: () => Navigator.pop(ctx),
          ),
          KButton(
            label: 'Add room',
            isCompact: true,
            onPressed: () {
              if (ctrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              controller.addRoom(ctrl.text);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showInviteOwner(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Invite unit owner'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KTextField(label: 'Full name', controller: nameCtrl),
            const SizedBox(height: KSpacing.s12),
            KTextField(
              label: 'Email',
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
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
            label: 'Send invitation',
            isCompact: true,
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty ||
                  emailCtrl.text.trim().isEmpty) {
                return;
              }
              Navigator.pop(ctx);
              controller.inviteOwner(emailCtrl.text, nameCtrl.text);
            },
          ),
        ],
      ),
    );
  }
}
