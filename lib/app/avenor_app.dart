import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/config/app_config.dart';
import '../core/l10n/app_localizations.dart';
import '../core/security/biometric_lock_service.dart';
import '../core/services/app_preferences.dart';
import '../design_system/components/empty_state.dart';
import '../design_system/components/env_ribbon.dart';
import '../design_system/theme/avenor_theme.dart';

/// Root `GetMaterialApp` configured from [AppConfig].
class AvenorApp extends StatefulWidget {
  const AvenorApp({
    super.key,
    required this.config,
    this.pages,
    this.initialRoute,
    this.preferences,
    this.devHomeBuilder,
  });

  final AppConfig config;
  final List<GetPage<dynamic>>? pages;
  final String? initialRoute;
  final AppPreferences? preferences;
  final Widget Function(VoidCallback onToggleTheme, bool isDark)?
      devHomeBuilder;

  @override
  State<AvenorApp> createState() => _AvenorAppState();
}

class _AvenorAppState extends State<AvenorApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    final prefs = widget.preferences;
    if (prefs != null && widget.pages != null) {
      return Obx(
        () => _buildApp(
          themeMode: prefs.themeMode.value,
          locale: prefs.locale.value,
        ),
      );
    }
    return _buildApp(themeMode: _themeMode);
  }

  Widget _buildApp({required ThemeMode themeMode, Locale? locale}) {
    final isDark = themeMode == ThemeMode.dark;

    return GetMaterialApp(
      title: widget.config.appDisplayName,
      debugShowCheckedModeBanner: false,
      theme: AvenorTheme.light(),
      darkTheme: AvenorTheme.dark(),
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        final content = EnvRibbon(
          label: widget.config.environment.ribbonLabel,
          child: child ?? const SizedBox.shrink(),
        );
        if (Get.isRegistered<BiometricLockService>()) {
          return BiometricLockGate(
            service: Get.find<BiometricLockService>(),
            child: content,
          );
        }
        return content;
      },
      initialRoute: widget.pages != null ? widget.initialRoute : null,
      getPages: widget.pages,
      home: widget.pages != null
          ? null
          : (widget.devHomeBuilder != null
              ? widget.devHomeBuilder!(_toggleTheme, isDark)
              : _FlavorSplashPlaceholder(config: widget.config)),
    );
  }
}

class _FlavorSplashPlaceholder extends StatelessWidget {
  const _FlavorSplashPlaceholder({required this.config});

  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: EmptyState(
        icon: LucideIcons.smartphone,
        headline: config.appDisplayName,
        message: config.variantName,
      ),
    );
  }
}
