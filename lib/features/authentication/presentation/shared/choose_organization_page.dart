import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/shared_routes.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/security/permission_service.dart';
import '../../../../core/security/session_service.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';

class ChooseOrganizationController extends GetxController {
  ChooseOrganizationController({
    required this.session,
    required this.permissions,
    required this.config,
    required this.resolveShellRoute,
  });

  final SessionService session;
  final PermissionService permissions;
  final AppConfig config;
  final String Function() resolveShellRoute;

  Future<void> selectOrganization(String orgId) async {
    await session.setActiveOrganization(orgId);
    if (!permissions.isCompatibleWithFlavor(config.flavor)) {
      Get.offAllNamed<void>(SharedRoutes.wrongApp);
      return;
    }
    Get.offAllNamed<void>(resolveShellRoute());
  }
}

class ChooseOrganizationPage extends GetView<ChooseOrganizationController> {
  const ChooseOrganizationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final localeCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(
          localeCode == 'id' ? 'Pilih organisasi' : 'Choose organization',
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          final orgs = controller.session.me.value?.organizations ?? const [];
          return ListView(
            padding: const EdgeInsets.all(KSpacing.s16),
            children: [
              Text(
                localeCode == 'id'
                    ? 'Akun Anda terhubung ke beberapa organisasi.'
                    : 'Your account belongs to multiple organizations.',
                style: type.body.copyWith(color: colors.textSecondary),
              ),
              const SizedBox(height: KSpacing.s16),
              KSection(
                title: localeCode == 'id' ? 'Organisasi' : 'Organizations',
                children: [
                  for (final org in orgs)
                    KListRow(
                      title: org.name,
                      supporting: '${org.orgRole} · ${org.projects.length} projects',
                      leading: Icon(
                        LucideIcons.building2,
                        color: colors.structural,
                      ),
                      trailing: Icon(
                        LucideIcons.chevronRight,
                        color: colors.textSecondary,
                      ),
                      onTap: () => controller.selectOrganization(org.id),
                    ),
                ],
              ),
            ],
          );
        }),
      ),
    );
  }
}
