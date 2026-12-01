import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/shared_routes.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_effect_listener.dart';
import '../../../../design_system/components/k_text_field.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';
import 'forgot_reset_password_controller.dart';

class ForgotResetPasswordPage extends GetView<ForgotResetPasswordController> {
  const ForgotResetPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final localeCode = Localizations.localeOf(context).languageCode;

    return KEffectListener(
      bus: controller.effects,
      failureMapper: (f) => FailureMessages.forContext(context, f),
      onNavigate: (route, _) => Get.offAllNamed<void>(SharedRoutes.signIn),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          title: Text(
            localeCode == 'id' ? 'Atur ulang kata sandi' : 'Reset password',
          ),
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(KSpacing.s24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Obx(() {
                  final resetMode = controller.isResetMode.value;
                  return Container(
                    padding: const EdgeInsets.all(KSpacing.s24),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: KRadii.mdAll,
                      border: Border.all(color: colors.divider),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (controller.linkSent.value) ...[
                          Text(
                            localeCode == 'id'
                                ? 'Jika email terdaftar, tautan atur ulang telah dikirim.'
                                : 'If that email is registered, a reset link has been sent.',
                            style: type.body.copyWith(color: colors.successText),
                          ),
                          const SizedBox(height: KSpacing.s16),
                        ],
                        if (!resetMode) ...[
                          KTextField(
                            label: 'Email',
                            controller: controller.emailController,
                            hint: 'name@company.com',
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: KSpacing.s24),
                          KButton(
                            label: localeCode == 'id'
                                ? 'Kirim tautan'
                                : 'Send reset link',
                            fullWidth: true,
                            isLoading: controller.isSubmitting.value,
                            onPressed: controller.sendResetLink,
                          ),
                        ] else ...[
                          KTextField(
                            label: localeCode == 'id'
                                ? 'Token atur ulang'
                                : 'Reset token',
                            controller: controller.tokenController,
                          ),
                          const SizedBox(height: KSpacing.s16),
                          KTextField(
                            label: localeCode == 'id'
                                ? 'Kata sandi baru (min. 10 karakter)'
                                : 'New password (min. 10 chars)',
                            controller: controller.newPasswordController,
                            obscureText: true,
                          ),
                          const SizedBox(height: KSpacing.s24),
                          KButton(
                            label: localeCode == 'id'
                                ? 'Simpan kata sandi'
                                : 'Reset password',
                            fullWidth: true,
                            isLoading: controller.isSubmitting.value,
                            onPressed: controller.resetPassword,
                          ),
                        ],
                        const SizedBox(height: KSpacing.s12),
                        KButton(
                          label: resetMode
                              ? (localeCode == 'id'
                                  ? 'Minta tautan baru'
                                  : 'Request a new link')
                              : (localeCode == 'id'
                                  ? 'Sudah punya token?'
                                  : 'Already have a reset token?'),
                          variant: KButtonVariant.tertiary,
                          isCompact: true,
                          onPressed: controller.toggleMode,
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
