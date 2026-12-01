import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/domain/result.dart';
import '../../../../core/domain/ui_effect.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/security/permission_service.dart';
import '../../../../core/utils/id_gen.dart';
import '../../../../design_system/components/empty_state.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_effect_listener.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_state_view.dart';
import '../../../../design_system/components/k_text_field.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../domain/entities/member_models.dart';
import '../../domain/repositories/member_repository.dart';

class AdminMembersController extends GetxController {
  AdminMembersController(this._repo);
  final MemberRepository _repo;

  final state = Rx<ViewState<List<OrgMember>>>(const Loading());
  final companiesState = Rx<ViewState<List<ContractorCompany>>>(const Loading());
  final effects = UiEffectBus();

  @override
  void onInit() {
    super.onInit();
    loadMembers();
    loadContractors();
  }

  Future<void> loadMembers() async {
    state.value = const Loading();
    final res = await _repo.listOrgMembers();
    state.value = switch (res) {
      Ok(:final value) => value.isEmpty ? const Empty() : Success(value),
      Err(:final failure) => Failure(failure),
    };
  }

  Future<void> loadContractors() async {
    companiesState.value = const Loading();
    final res = await _repo.listContractorCompanies();
    companiesState.value = switch (res) {
      Ok(:final value) => value.isEmpty ? const Empty() : Success(value),
      Err(:final failure) => Failure(failure),
    };
  }

  Future<void> inviteMember({
    required String email,
    required String name,
    required String orgRole,
  }) async {
    final res = await _repo.inviteOrgMember(
      email: email,
      name: name,
      orgRole: orgRole,
    );
    switch (res) {
      case Ok():
        effects.emit(const ShowMessage(MessageKey.savedOnPhone));
        await loadMembers();
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  Future<void> createCompany({
    required String name,
    String? email,
    String? phone,
  }) async {
    final res = await _repo.createContractorCompany(
      id: IdGen.v7(),
      name: name,
      contactEmail: email,
      contactPhone: phone,
    );
    switch (res) {
      case Ok():
        effects.emit(const ShowMessage(MessageKey.savedOnPhone));
        await loadContractors();
      case Err(:final failure):
        effects.emit(ShowFailure(failure));
    }
  }

  Future<void> inviteTechnician({
    required String companyId,
    required String email,
    required String name,
  }) async {
    final res = await _repo.inviteTechnician(
      companyId: companyId,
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

class AdminMembersPage extends GetView<AdminMembersController> {
  const AdminMembersPage({super.key, this.initialTab = 0});
  final int initialTab;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final perms = Get.find<PermissionService>();
    final localeCode = Localizations.localeOf(context).languageCode;

    return KEffectListener(
      bus: controller.effects,
      messageMapper: (k) => FailureMessages.messageForContext(context, k),
      failureMapper: (f) => FailureMessages.forContext(context, f),
      child: DefaultTabController(
        length: 2,
        initialIndex: initialTab,
        child: Scaffold(
          backgroundColor: colors.background,
          appBar: AppBar(
            title: const Text('Members & contractors'),
            bottom: const TabBar(
              tabs: [
                Tab(text: 'Members'),
                Tab(text: 'Contractors'),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              Column(
                children: [
                  if (perms.can('member.manage'))
                    Padding(
                      padding: const EdgeInsets.all(KSpacing.s16),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: KButton(
                          label: 'Invite member',
                          icon: LucideIcons.userPlus,
                          isCompact: true,
                          onPressed: () => _showInviteMember(context),
                        ),
                      ),
                    ),
                  Expanded(
                    child: Obx(
                      () => KStateView<List<OrgMember>>(
                        state: controller.state.value,
                        onRetry: controller.loadMembers,
                        emptyBuilder: (_) => const EmptyState(
                          icon: LucideIcons.users,
                          headline: 'No members',
                          message: 'Invite members to your organization.',
                        ),
                        builder: (context, items) => ListView(
                          padding: const EdgeInsets.all(KSpacing.s16),
                          children: [
                            KSection(
                              title: 'Members',
                              children: [
                                for (final m in items)
                                  KListRow(
                                    title: m.name,
                                    supporting: '${m.email} · ${m.orgRole}',
                                    leading: Icon(
                                      LucideIcons.user,
                                      color: colors.structural,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  if (perms.can('project.member.manage'))
                    Padding(
                      padding: const EdgeInsets.all(KSpacing.s16),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: KButton(
                          label: 'Add contractor company',
                          icon: LucideIcons.plus,
                          isCompact: true,
                          onPressed: () => _showAddCompany(context),
                        ),
                      ),
                    ),
                  Expanded(
                    child: Obx(
                      () => KStateView<List<ContractorCompany>>(
                        state: controller.companiesState.value,
                        onRetry: controller.loadContractors,
                        emptyBuilder: (_) => const EmptyState(
                          icon: LucideIcons.hardHat,
                          headline: 'No contractor companies',
                          message: 'Add a contractor company to assign repairs.',
                        ),
                        builder: (context, items) => ListView(
                          padding: const EdgeInsets.all(KSpacing.s16),
                          children: [
                            KSection(
                              title: 'Contractor companies',
                              children: [
                                for (final c in items)
                                  KListRow(
                                    title: c.name,
                                    supporting: c.contactEmail ?? c.status,
                                    leading: Icon(
                                      LucideIcons.hardHat,
                                      color: colors.structural,
                                    ),
                                    trailing: KButton(
                                      label: 'Invite tech',
                                      variant: KButtonVariant.tertiary,
                                      isCompact: true,
                                      onPressed: () =>
                                          _showInviteTech(context, c.id),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showInviteMember(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Invite member'),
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
              controller.inviteMember(
                email: emailCtrl.text,
                name: nameCtrl.text,
                orgRole: 'member',
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showAddCompany(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New contractor company'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KTextField(label: 'Company name', controller: nameCtrl),
            const SizedBox(height: KSpacing.s12),
            KTextField(label: 'Contact email', controller: emailCtrl),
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
            label: 'Create company',
            isCompact: true,
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              controller.createCompany(
                name: nameCtrl.text,
                email: emailCtrl.text,
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showInviteTech(BuildContext context, String companyId) async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Invite technician'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KTextField(label: 'Technician name', controller: nameCtrl),
            const SizedBox(height: KSpacing.s12),
            KTextField(label: 'Email', controller: emailCtrl),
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
              controller.inviteTechnician(
                companyId: companyId,
                email: emailCtrl.text,
                name: nameCtrl.text,
              );
            },
          ),
        ],
      ),
    );
  }
}
