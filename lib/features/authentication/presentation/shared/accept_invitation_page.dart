import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/l10n/failure_messages.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_effect_listener.dart';
import '../../../../design_system/components/k_text_field.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import 'accept_invitation_controller.dart';

class AcceptInvitationPage extends GetView<AcceptInvitationController> {
  const AcceptInvitationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final localeCode = Localizations.localeOf(context).languageCode;

    return KEffectListener(
      bus: controller.effects,
      failureMapper: (f) => FailureMessages.forContext(context, f),
      onNavigate: (route, args) => Get.offAllNamed<void>(route, arguments: args),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          title: Text(
            localeCode == 'id' ? 'Terima undangan' : 'Accept invitation',
          ),
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(KSpacing.s24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Container(
                  padding: const EdgeInsets.all(KSpacing.s24),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: KRadii.mdAll,
                    border: Border.all(color: colors.divider),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      KTextField(
                        label: localeCode == 'id'
                            ? 'Token undangan'
                            : 'Invitation token',
                        controller: controller.tokenController,
                      ),
                      const SizedBox(height: KSpacing.s16),
                      KTextField(
                        label: localeCode == 'id' ? 'Nama lengkap' : 'Full name',
                        controller: controller.nameController,
                      ),
                      const SizedBox(height: KSpacing.s16),
                      KTextField(
                        label: localeCode == 'id'
                            ? 'Buat kata sandi (min. 10 karakter)'
                            : 'Create password (min. 10 chars)',
                        controller: controller.passwordController,
                        obscureText: true,
                      ),
                      const SizedBox(height: KSpacing.s24),
                      Obx(
                        () => KButton(
                          label: localeCode == 'id'
                              ? 'Aktifkan akun'
                              : 'Accept invitation',
                          fullWidth: true,
                          isLoading: controller.isSubmitting.value,
                          onPressed: controller.accept,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
