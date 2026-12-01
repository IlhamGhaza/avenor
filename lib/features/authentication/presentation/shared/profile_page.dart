import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/domain/enums.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/security/biometric_lock_service.dart';
import '../../../../core/security/security_hardening.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_effect_listener.dart';
import '../../../../design_system/components/k_list_row.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_text_field.dart';
import '../../../../design_system/components/status_chip.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';
import '../../domain/entities/auth_models.dart';
import 'profile_controller.dart';

class ProfilePage extends GetView<ProfileController> {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final localeCode = Localizations.localeOf(context).languageCode;
    final isId = localeCode == 'id';
    final integrity = Get.isRegistered<DeviceIntegrityService>()
        ? Get.find<DeviceIntegrityService>()
        : null;

    return KEffectListener(
      bus: controller.effects,
      messageMapper: (k) => FailureMessages.messageForContext(context, k),
      failureMapper: (f) => FailureMessages.forContext(context, f),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          title: Text(isId ? 'Profil & keamanan' : 'Profile & security'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(KSpacing.s16),
          children: [
            if (integrity != null && integrity.isCompromised) ...[
              Container(
                padding: const EdgeInsets.all(KSpacing.s12),
                decoration: BoxDecoration(
                  color: colors.warningTint,
                  borderRadius: KRadii.mdAll,
                  border: Border.all(color: colors.warningText),
                ),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.shieldAlert,
                      size: 20,
                      color: colors.warningText,
                    ),
                    const SizedBox(width: KSpacing.s12),
                    Expanded(
                      child: Text(
                        isId
                            ? 'Perangkat ini terdeteksi dimodifikasi (root/jailbreak). Data lokal tetap terenkripsi.'
                            : 'This device appears modified (rooted/jailbroken). Local data remains encrypted.',
                        style: type.body.copyWith(color: colors.warningText),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: KSpacing.s16),
            ],
            KSection(
              title: isId ? 'Profil' : 'Profile',
              children: [
                Padding(
                  padding: const EdgeInsets.all(KSpacing.s16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      KTextField(
                        label: isId ? 'Nama' : 'Name',
                        controller: controller.nameController,
                      ),
                      const SizedBox(height: KSpacing.s16),
                      KTextField(
                        label: isId ? 'Telepon' : 'Phone',
                        controller: controller.phoneController,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: KSpacing.s16),
                      Obx(
                        () => KButton(
                          label: isId ? 'Simpan perubahan' : 'Save changes',
                          isLoading: controller.isSavingProfile.value,
                          onPressed: controller.saveProfile,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: KSpacing.s16),
            KSection(
              title: isId ? 'Ubah kata sandi' : 'Change password',
              children: [
                Padding(
                  padding: const EdgeInsets.all(KSpacing.s16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      KTextField(
                        label: isId ? 'Kata sandi saat ini' : 'Current password',
                        controller: controller.currentPasswordController,
                        obscureText: true,
                      ),
                      const SizedBox(height: KSpacing.s16),
                      KTextField(
                        label: isId
                            ? 'Kata sandi baru (min. 10 karakter)'
                            : 'New password (min. 10 chars)',
                        controller: controller.newPasswordController,
                        obscureText: true,
                      ),
                      const SizedBox(height: KSpacing.s16),
                      Obx(
                        () => KButton(
                          label: isId
                              ? 'Perbarui kata sandi'
                              : 'Update password',
                          variant: KButtonVariant.secondary,
                          isLoading: controller.isChangingPassword.value,
                          onPressed: controller.changePassword,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: KSpacing.s16),
            KSection(
              title: isId ? 'Sesi aktif' : 'Active sessions',
              trailing: IconButton(
                tooltip: isId ? 'Muat ulang sesi' : 'Refresh sessions',
                icon: Icon(
                  LucideIcons.refreshCw,
                  size: 18,
                  color: colors.textSecondary,
                ),
                onPressed: controller.loadSessions,
              ),
              children: [
                Obx(() {
                  final st = controller.sessionsState.value;
                  return switch (st) {
                    Loading() => const Padding(
                        padding: EdgeInsets.all(KSpacing.s16),
                        child: Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      ),
                    Empty() || Offline() || Forbidden() => Padding(
                        padding: const EdgeInsets.all(KSpacing.s16),
                        child: Text(
                          isId
                              ? 'Tidak ada sesi aktif ditemukan.'
                              : 'No active sessions found.',
                          style:
                              type.body.copyWith(color: colors.textSecondary),
                        ),
                      ),
                    Failure(:final failure) => Padding(
                        padding: const EdgeInsets.all(KSpacing.s16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              FailureMessages.forContext(context, failure),
                              style:
                                  type.body.copyWith(color: colors.dangerText),
                            ),
                            const SizedBox(height: KSpacing.s8),
                            KButton(
                              label: isId ? 'Coba lagi' : 'Retry',
                              variant: KButtonVariant.secondary,
                              isCompact: true,
                              onPressed: controller.loadSessions,
                            ),
                          ],
                        ),
                      ),
                    Success(:final data) => Column(
                        children: [
                          for (final s in data)
                            _SessionRow(
                              session: s,
                              isId: isId,
                              isRevoking:
                                  controller.revokingSessionId.value == s.id,
                              onRevoke: () =>
                                  _confirmRevoke(context, s, isId),
                            ),
                        ],
                      ),
                  };
                }),
              ],
            ),
            if (Get.isRegistered<BiometricLockService>()) ...[
              const SizedBox(height: KSpacing.s16),
              KSection(
                title: isId ? 'Keamanan perangkat' : 'Device security',
                children: [
                  Obx(() {
                    final bio = Get.find<BiometricLockService>();
                    return SwitchListTile(
                      title: Text(
                        isId ? 'Kunci biometrik' : 'Biometric unlock',
                      ),
                      subtitle: Text(
                        isId
                            ? 'Kunci aplikasi setelah 5 menit di latar belakang'
                            : 'Lock app after 5 minutes in background',
                      ),
                      value: bio.isEnabled.value,
                      onChanged: (v) => bio.setEnabled(v),
                    );
                  }),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _confirmRevoke(
    BuildContext context,
    UserSession session,
    bool isId,
  ) async {
    final deviceLabel = session.deviceName ?? session.platform;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isId ? 'Keluarkan sesi?' : 'Sign out session?'),
        content: Text(
          isId
              ? 'Perangkat "$deviceLabel" akan segera keluar dan harus masuk ulang.'
              : 'Device "$deviceLabel" will be signed out immediately.',
        ),
        actions: [
          KButton(
            label: isId ? 'Batal' : 'Cancel',
            variant: KButtonVariant.tertiary,
            isCompact: true,
            onPressed: () => Navigator.pop(ctx),
          ),
          KButton(
            label: isId ? 'Keluarkan' : 'Sign out',
            variant: KButtonVariant.destructive,
            isCompact: true,
            onPressed: () {
              Navigator.pop(ctx);
              controller.revokeSession(session.id);
            },
          ),
        ],
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({
    required this.session,
    required this.isId,
    required this.isRevoking,
    required this.onRevoke,
  });

  final UserSession session;
  final bool isId;
  final bool isRevoking;
  final VoidCallback onRevoke;

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final title = session.deviceName?.isNotEmpty == true
        ? session.deviceName!
        : '${session.platform.toUpperCase()} (${session.clientApp})';
    final lastUsed = session.lastUsedAt.length >= 16
        ? session.lastUsedAt.substring(0, 16).replaceFirst('T', ' ')
        : session.lastUsedAt;
    final appLabel = session.clientApp == 'admin' ? 'AVENOR Admin' : 'AVENOR Field';
    final parts = <String>[
      appLabel,
      if (session.ip != null && session.ip!.isNotEmpty) session.ip!,
      if (lastUsed.isNotEmpty) lastUsed,
    ];

    return KListRow(
      key: ValueKey('session_${session.id}'),
      title: title,
      supporting: parts.join(' · '),
      leading: Icon(
        session.platform == 'ios'
            ? LucideIcons.smartphone
            : LucideIcons.tabletSmartphone,
        color: colors.structural,
      ),
      trailing: session.isCurrent
          ? StatusChip(
              label: isId ? 'Perangkat ini' : 'This device',
              icon: LucideIcons.checkCircle2,
              tone: KStatusTone.success,
            )
          : KButton(
              label: isId ? 'Keluarkan' : 'Revoke',
              variant: KButtonVariant.destructive,
              isCompact: true,
              isLoading: isRevoking,
              onPressed: onRevoke,
            ),
    );
  }
}
