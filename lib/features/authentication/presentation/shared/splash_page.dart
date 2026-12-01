import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/domain/app_failure.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';
import 'splash_controller.dart';

class SplashPage extends GetView<SplashController> {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final config = Get.find<AppConfig>();
    final localeCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Obx(() {
          final current = controller.state.value;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(KSpacing.s24),
              child: switch (current) {
                Failure(:final failure) => ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          failure is UpdateRequiredFailure
                              ? LucideIcons.arrowUpCircle
                              : LucideIcons.wifiOff,
                          size: 40,
                          color: colors.structural,
                        ),
                        const SizedBox(height: KSpacing.s16),
                        Text(
                          FailureMessages.forContext(context, failure),
                          textAlign: TextAlign.center,
                          style: type.bodyLarge.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: KSpacing.s24),
                        if (failure is! UpdateRequiredFailure)
                          KButton(
                            label: localeCode == 'id' ? 'Coba lagi' : 'Try again',
                            onPressed: controller.resolveLaunch,
                          ),
                      ],
                    ),
                  ),
                _ => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: colors.structural,
                          borderRadius: KRadii.mdAll,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'A',
                          style: type.display.copyWith(
                            color: colors.background,
                          ),
                        ),
                      ),
                      const SizedBox(height: KSpacing.s16),
                      Text(
                        config.appDisplayName,
                        style: type.h2.copyWith(color: colors.textPrimary),
                      ),
                      const SizedBox(height: KSpacing.s24),
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.primaryAction,
                        ),
                      ),
                    ],
                  ),
              },
            ),
          );
        }),
      ),
    );
  }
}
