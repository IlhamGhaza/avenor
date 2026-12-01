import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/shared_routes.dart';
import '../../../../core/config/app_config.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';
import 'more_controller.dart';

class MorePage extends GetView<MoreController> {
  const MorePage({
    super.key,
    this.extraSections = const [],
    this.syncCenterRoute,
  });

  final List<Widget> extraSections;
  final String? syncCenterRoute;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final localeCode = Localizations.localeOf(context).languageCode;

    return ListView(
      padding: const EdgeInsets.all(KSpacing.s16),
      children: [
        Obx(() {
          final user = controller.session.me.value?.user;
          final org = controller.session.activeOrganization;
          return KSection(
            title: localeCode == 'id' ? 'Akun' : 'Account',
            children: [
              KListRow(
                title: user?.name ?? 'User',
                supporting: '${user?.email ?? ''} · ${org?.name ?? ''}',
                leading: Icon(LucideIcons.user, color: colors.structural),
                trailing: Icon(
                  LucideIcons.chevronRight,
                  color: colors.textSecondary,
                ),
                onTap: () => Get.toNamed<void>(SharedRoutes.profile),
              ),
              if ((controller.session.me.value?.organizations.length ?? 0) > 1)
                KListRow(
                  title: localeCode == 'id'
                      ? 'Ganti organisasi'
                      : 'Switch organization',
                  supporting: org?.name,
                  leading: Icon(
                    LucideIcons.building2,
                    color: colors.structural,
                  ),
                  trailing: Icon(
                    LucideIcons.chevronRight,
                    color: colors.textSecondary,
                  ),
                  onTap: () => Get.toNamed<void>(SharedRoutes.organizations),
                ),
              if (controller.config.flavor == AppFlavor.field &&
                  syncCenterRoute != null)
                KListRow(
                  title: 'Sync Center',
                  supporting: localeCode == 'id'
                      ? 'Antrean sinkron & status offline'
                      : 'Pending uploads & offline queue',
                  leading: Icon(
                    LucideIcons.refreshCw,
                    color: colors.structural,
                  ),
                  trailing: Icon(
                    LucideIcons.chevronRight,
                    color: colors.textSecondary,
                  ),
                  onTap: () => Get.toNamed<void>(syncCenterRoute!),
                ),
            ],
          );
        }),
        for (final section in extraSections) ...[
          const SizedBox(height: KSpacing.s16),
          section,
        ],
        const SizedBox(height: KSpacing.s16),
        KSection(
          title: localeCode == 'id' ? 'Preferensi' : 'Preferences',
          children: [
            Obx(
              () => KListRow(
                title: localeCode == 'id' ? 'Tampilan' : 'Appearance',
                supporting: controller.preferences.themeMode.value.name,
                leading: Icon(LucideIcons.sunMoon, color: colors.structural),
                onTap: () => _pickTheme(context, localeCode),
              ),
            ),
            Obx(
              () => KListRow(
                title: localeCode == 'id' ? 'Bahasa' : 'Language',
                supporting: controller.preferences.locale.value.languageCode == 'id'
                    ? 'Bahasa Indonesia'
                    : 'English',
                leading: Icon(LucideIcons.languages, color: colors.structural),
                onTap: () => _pickLanguage(context, localeCode),
              ),
            ),
          ],
        ),
        const SizedBox(height: KSpacing.s16),
        KSection(
          title: localeCode == 'id' ? 'Tentang' : 'About',
          children: [
            KListRow(
              title: controller.config.appDisplayName,
              supporting:
                  'v${controller.config.appVersion} (${controller.config.variantName})',
              leading: Icon(LucideIcons.info, color: colors.structural),
            ),
          ],
        ),
        const SizedBox(height: KSpacing.s24),
        KButton(
          label: localeCode == 'id' ? 'Keluar' : 'Sign out',
          variant: KButtonVariant.destructive,
          fullWidth: true,
          onPressed: () => _confirmSignOut(context, colors, type, localeCode),
        ),
      ],
    );
  }

  Future<void> _pickTheme(BuildContext context, String localeCode) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(localeCode == 'id' ? 'Ikuti sistem' : 'System'),
              onTap: () {
                controller.setThemeMode(ThemeMode.system);
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              title: Text(localeCode == 'id' ? 'Terang' : 'Light'),
              onTap: () {
                controller.setThemeMode(ThemeMode.light);
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              title: Text(localeCode == 'id' ? 'Gelap' : 'Dark'),
              onTap: () {
                controller.setThemeMode(ThemeMode.dark);
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickLanguage(BuildContext context, String localeCode) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('English'),
              onTap: () {
                controller.setLocale('en');
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              title: const Text('Bahasa Indonesia'),
              onTap: () {
                controller.setLocale('id');
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmSignOut(
    BuildContext context,
    KColors colors,
    KTypography type,
    String localeCode,
  ) async {
    final pending = await controller.pendingOperationsCount();
    if (!context.mounted) return;
    if (pending == 0) {
      await controller.signOut();
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          localeCode == 'id'
              ? 'Ada $pending perubahan belum tersinkron'
              : '$pending changes not synced yet',
        ),
        content: Text(
          localeCode == 'id'
              ? 'Pilih apakah perubahan ini tetap disimpan di ponsel untuk masuk berikutnya atau dihapus.'
              : 'Choose whether to keep pending work on this phone for next sign-in or discard it.',
          style: type.body.copyWith(color: colors.textSecondary),
        ),
        actions: [
          KButton(
            label: localeCode == 'id' ? 'Batal' : 'Cancel',
            variant: KButtonVariant.tertiary,
            isCompact: true,
            onPressed: () => Navigator.pop(ctx),
          ),
          KButton(
            label: localeCode == 'id' ? 'Simpan di ponsel' : 'Keep on phone',
            variant: KButtonVariant.secondary,
            isCompact: true,
            onPressed: () {
              Navigator.pop(ctx);
              controller.signOut(discardLocal: false);
            },
          ),
          KButton(
            label: localeCode == 'id' ? 'Hapus' : 'Discard',
            variant: KButtonVariant.destructive,
            isCompact: true,
            onPressed: () {
              Navigator.pop(ctx);
              controller.signOut(discardLocal: true);
            },
          ),
        ],
      ),
    );
  }
}
