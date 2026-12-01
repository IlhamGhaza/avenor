import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/domain/enums.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/domain/ui_effect.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/security/permission_service.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_effect_listener.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_state_view.dart';
import '../../../../design_system/components/k_text_field.dart';
import '../../../../design_system/components/status_chip.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../domain/entities/member_models.dart';
import '../../domain/repositories/member_repository.dart';

class AdminOrgSettingsController extends GetxController {
  AdminOrgSettingsController(this._repo, this._perms);

  final MemberRepository _repo;
  final PermissionService _perms;

  final state = Rx<ViewState<OrganizationDetail>>(const Loading());
  final isSaving = false.obs;
  final effects = UiEffectBus();

  final nameCtrl = TextEditingController();
  final criticalCtrl = TextEditingController();
  final majorCtrl = TextEditingController();
  final minorCtrl = TextEditingController();
  final cosmeticCtrl = TextEditingController();

  bool get canEdit => _perms.can('member.manage');

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    state.value = const Loading();
    final res = await _repo.getOrganization();
    switch (res) {
      case Ok(:final value):
        _populate(value);
        state.value = Success(value);
      case Err(:final failure):
        state.value = Failure(failure);
    }
  }

  void _populate(OrganizationDetail org) {
    nameCtrl.text = org.name;
    criticalCtrl.text = '${org.defaultSlaHours['critical'] ?? 24}';
    majorCtrl.text = '${org.defaultSlaHours['major'] ?? 72}';
    minorCtrl.text = '${org.defaultSlaHours['minor'] ?? 168}';
    cosmeticCtrl.text = '${org.defaultSlaHours['cosmetic'] ?? 336}';
  }

  Future<void> save() async {
    if (!canEdit || isSaving.value) return;
    final name = nameCtrl.text.trim();
    if (name.length < 2) return;

    int parseSla(TextEditingController c, int fallback) {
      final v = int.tryParse(c.text.trim()) ?? fallback;
      return v.clamp(1, 8760);
    }

    isSaving.value = true;
    final res = await _repo.updateOrganization(
      name: name,
      settings: {
        'default_sla_hours': {
          'critical': parseSla(criticalCtrl, 24),
          'major': parseSla(majorCtrl, 72),
          'minor': parseSla(minorCtrl, 168),
          'cosmetic': parseSla(cosmeticCtrl, 336),
        },
      },
    );
    isSaving.value = false;

    switch (res) {
      case Ok(:final value):
        _populate(value);
        state.value = Success(value);
        effects.emit(const ShowMessage(MessageKey.savedOnPhone));
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    criticalCtrl.dispose();
    majorCtrl.dispose();
    minorCtrl.dispose();
    cosmeticCtrl.dispose();
    effects.dispose();
    super.onClose();
  }
}

/// A-SET-02 — Organization settings (`FR-ADM-03`, Org Admin only).
class AdminOrgSettingsPage extends GetView<AdminOrgSettingsController> {
  const AdminOrgSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final isId = Localizations.localeOf(context).languageCode == 'id';

    return KEffectListener(
      bus: controller.effects,
      messageMapper: (k) => FailureMessages.messageForContext(context, k),
      failureMapper: (f) => FailureMessages.forContext(context, f),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          title: Text(
            isId ? 'Pengaturan organisasi' : 'Organization settings',
          ),
        ),
        body: Obx(
          () => KStateView<OrganizationDetail>(
            state: controller.state.value,
            onRetry: controller.load,
            builder: (context, org) => ListView(
              padding: const EdgeInsets.all(KSpacing.s16),
              children: [
                KSection(
                  title: isId ? 'Identitas organisasi' : 'Organization',
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(KSpacing.s16),
                      child: KTextField(
                        label: isId ? 'Nama organisasi' : 'Organization name',
                        controller: controller.nameCtrl,
                        enabled: controller.canEdit,
                      ),
                    ),
                    KListRow(
                      title: 'Slug',
                      supporting: org.slug,
                      trailing: StatusChip(
                        label: org.status,
                        icon: LucideIcons.building,
                        tone: org.status == 'active'
                            ? KStatusTone.success
                            : KStatusTone.neutral,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: KSpacing.s16),
                KSection(
                  title: isId
                      ? 'Default SLA proyek baru (jam kalender)'
                      : 'Default SLA for new projects (calendar hours)',
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(KSpacing.s16),
                      child: Column(
                        children: [
                          KTextField(
                            label: isId ? 'Kritis (jam)' : 'Critical (hours)',
                            controller: controller.criticalCtrl,
                            keyboardType: TextInputType.number,
                            enabled: controller.canEdit,
                          ),
                          const SizedBox(height: KSpacing.s12),
                          KTextField(
                            label: isId ? 'Mayor (jam)' : 'Major (hours)',
                            controller: controller.majorCtrl,
                            keyboardType: TextInputType.number,
                            enabled: controller.canEdit,
                          ),
                          const SizedBox(height: KSpacing.s12),
                          KTextField(
                            label: isId ? 'Minor (jam)' : 'Minor (hours)',
                            controller: controller.minorCtrl,
                            keyboardType: TextInputType.number,
                            enabled: controller.canEdit,
                          ),
                          const SizedBox(height: KSpacing.s12),
                          KTextField(
                            label:
                                isId ? 'Kosmetik (jam)' : 'Cosmetic (hours)',
                            controller: controller.cosmeticCtrl,
                            keyboardType: TextInputType.number,
                            enabled: controller.canEdit,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (controller.canEdit) ...[
                  const SizedBox(height: KSpacing.s24),
                  Obx(
                    () => KButton(
                      label: isId ? 'Simpan pengaturan' : 'Save settings',
                      isLoading: controller.isSaving.value,
                      onPressed: controller.save,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
