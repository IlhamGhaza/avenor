import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/l10n/failure_messages.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_effect_listener.dart';
import '../../../../design_system/components/k_section.dart';
import '../../../../design_system/components/k_text_field.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import 'profile_controller.dart';

class ProfilePage extends GetView<ProfileController> {
  const ProfilePage({super.key});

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
        appBar: AppBar(
          title: Text(localeCode == 'id' ? 'Profil & keamanan' : 'Profile & security'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(KSpacing.s16),
          children: [
            KSection(
              title: localeCode == 'id' ? 'Profil' : 'Profile',
              children: [
                Padding(
                  padding: const EdgeInsets.all(KSpacing.s16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      KTextField(
                        label: localeCode == 'id' ? 'Nama' : 'Name',
                        controller: controller.nameController,
                      ),
                      const SizedBox(height: KSpacing.s16),
                      KTextField(
                        label: localeCode == 'id' ? 'Telepon' : 'Phone',
                        controller: controller.phoneController,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: KSpacing.s16),
                      Obx(
                        () => KButton(
                          label: localeCode == 'id'
                              ? 'Simpan perubahan'
                              : 'Save changes',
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
              title: localeCode == 'id' ? 'Ubah kata sandi' : 'Change password',
              children: [
                Padding(
                  padding: const EdgeInsets.all(KSpacing.s16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      KTextField(
                        label: localeCode == 'id'
                            ? 'Kata sandi saat ini'
                            : 'Current password',
                        controller: controller.currentPasswordController,
                        obscureText: true,
                      ),
                      const SizedBox(height: KSpacing.s16),
                      KTextField(
                        label: localeCode == 'id'
                            ? 'Kata sandi baru (min. 10 karakter)'
                            : 'New password (min. 10 chars)',
                        controller: controller.newPasswordController,
                        obscureText: true,
                      ),
                      const SizedBox(height: KSpacing.s16),
                      Obx(
                        () => KButton(
                          label: localeCode == 'id'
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
          ],
        ),
      ),
    );
  }
}
