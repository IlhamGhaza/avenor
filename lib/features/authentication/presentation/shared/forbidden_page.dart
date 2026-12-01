import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../design_system/components/k_button.dart';
import '../../../../design_system/tokens/k_colors.dart';
import '../../../../design_system/tokens/k_spacing.dart';
import '../../../../design_system/tokens/k_typography.dart';

class ForbiddenPage extends StatelessWidget {
  const ForbiddenPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.kColors;
    final type = context.kType;
    final localeCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(localeCode == 'id' ? 'Akses ditolak' : 'Access denied'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(KSpacing.s24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.shieldAlert, size: 48, color: colors.structural),
                const SizedBox(height: KSpacing.s16),
                Text(
                  localeCode == 'id'
                      ? 'Minta akses kepada manajer proyek Anda.'
                      : 'Ask your project manager for access.',
                  style: type.h2.copyWith(color: colors.textPrimary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: KSpacing.s24),
                KButton(
                  label: localeCode == 'id' ? 'Kembali' : 'Go back',
                  variant: KButtonVariant.secondary,
                  onPressed: () => Get.back<void>(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
