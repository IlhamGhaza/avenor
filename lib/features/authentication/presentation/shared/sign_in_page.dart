import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/shared_routes.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/components/k_effect_listener.dart';
import '../../../../design_system/components/k_text_field.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';
import 'sign_in_controller.dart';

class SignInPage extends GetView<SignInController> {
  const SignInPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final config = Get.find<AppConfig>();
    final localeCode = Localizations.localeOf(context).languageCode;

    return KEffectListener(
      bus: controller.effects,
      failureMapper: (f) => FailureMessages.forContext(context, f),
      onNavigate: (route, args) => Get.offAllNamed<void>(route, arguments: args),
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: KSpacing.s24,
                vertical: KSpacing.s32,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        config.appDisplayName,
                        style: type.label.copyWith(color: colors.accentText),
                      ),
                      const SizedBox(height: KSpacing.s8),
                      Text(
                        localeCode == 'id'
                            ? 'Masuk ke akun Anda'
                            : 'Sign in to AVENOR',
                        style: type.h1.copyWith(color: colors.textPrimary),
                      ),
                      const SizedBox(height: KSpacing.s8),
                      Text(
                        localeCode == 'id'
                            ? 'Gunakan email dan kata sandi yang terdaftar.'
                            : 'Use your organization email and password.',
                        style: type.body.copyWith(color: colors.textSecondary),
                      ),
                      const SizedBox(height: KSpacing.s24),
                      Container(
                        padding: const EdgeInsets.all(KSpacing.s24),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: KRadii.mdAll,
                          border: Border.all(color: colors.divider),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Obx(
                              () => KTextField(
                                label: 'Email',
                                controller: controller.emailController,
                                hint: 'name@company.com',
                                errorText: controller.emailError.value,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.email],
                              ),
                            ),
                            const SizedBox(height: KSpacing.s16),
                            Obx(
                              () => KTextField(
                                label: localeCode == 'id'
                                    ? 'Kata sandi'
                                    : 'Password',
                                controller: controller.passwordController,
                                obscureText: controller.obscurePassword.value,
                                errorText: controller.passwordError.value,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [AutofillHints.password],
                                onSubmitted: (_) => controller.signIn(),
                                suffixIcon: IconButton(
                                  tooltip: controller.obscurePassword.value
                                      ? 'Show password'
                                      : 'Hide password',
                                  onPressed: controller.toggleObscure,
                                  icon: Icon(
                                    controller.obscurePassword.value
                                        ? LucideIcons.eye
                                        : LucideIcons.eyeOff,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                            Obx(() {
                              final err = controller.formError.value;
                              if (err == null) return const SizedBox.shrink();
                              return Padding(
                                padding: const EdgeInsets.only(top: KSpacing.s12),
                                child: Text(
                                  err,
                                  style: type.body.copyWith(
                                    color: colors.dangerText,
                                  ),
                                ),
                              );
                            }),
                            const SizedBox(height: KSpacing.s24),
                            Obx(
                              () => KButton(
                                label: localeCode == 'id' ? 'Masuk' : 'Sign in',
                                fullWidth: true,
                                isLoading: controller.isSubmitting.value,
                                onPressed: controller.signIn,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: KSpacing.s16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          KButton(
                            label: localeCode == 'id'
                                ? 'Lupa kata sandi?'
                                : 'Forgot password?',
                            variant: KButtonVariant.tertiary,
                            isCompact: true,
                            onPressed: () =>
                                Get.toNamed<void>(SharedRoutes.forgotPassword),
                          ),
                          KButton(
                            label: localeCode == 'id'
                                ? 'Terima undangan'
                                : 'Accept invitation',
                            variant: KButtonVariant.tertiary,
                            isCompact: true,
                            onPressed: () => Get.toNamed<void>(
                              SharedRoutes.acceptInvitation,
                            ),
                          ),
                        ],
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
