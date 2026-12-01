import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/shared_routes.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/security/session_service.dart';
import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';

class WrongAppPage extends StatelessWidget {
  const WrongAppPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final config = Get.find<AppConfig>();
    final localeCode = Localizations.localeOf(context).languageCode;
    final targetApp =
        config.flavor == AppFlavor.field ? 'AVENOR Admin' : 'AVENOR Field';

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(KSpacing.s24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.smartphone,
                    size: 48,
                    color: colors.structural,
                  ),
                  const SizedBox(height: KSpacing.s16),
                  Text(
                    localeCode == 'id'
                        ? 'Akun ini menggunakan $targetApp'
                        : 'This account uses $targetApp',
                    style: type.h1.copyWith(color: colors.textPrimary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: KSpacing.s8),
                  Text(
                    localeCode == 'id'
                        ? 'Peran Anda di organisasi aktif tidak tersedia di ${config.appDisplayName}.'
                        : 'Your role in the active organization is not served in ${config.appDisplayName}.',
                    style: type.body.copyWith(color: colors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: KSpacing.s24),
                  KButton(
                    label: localeCode == 'id' ? 'Keluar' : 'Sign out',
                    fullWidth: true,
                    onPressed: () async {
                      await Get.find<SessionService>().clearSession(
                        callRemoteLogout: true,
                      );
                      Get.offAllNamed<void>(SharedRoutes.signIn);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
