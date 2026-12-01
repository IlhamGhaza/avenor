import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:local_auth/local_auth.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../design_system/components/k_button.dart';
import '../../design_system/tokens/k_colors.dart';
import '../../design_system/tokens/k_spacing.dart';
import '../../design_system/tokens/k_typography.dart';
import '../domain/clock.dart';
import 'secure_store.dart';

/// Platform biometric driver abstraction (`M2-13`, `SEC-13`).
abstract interface class BiometricAuthDriver {
  Future<bool> isSupported();
  Future<bool> authenticate(String localizedReason);
}

class LocalAuthBiometricDriver implements BiometricAuthDriver {
  LocalAuthBiometricDriver({LocalAuthentication? auth})
      : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isSupported() async {
    try {
      return await _auth.canCheckBiometrics || await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String localizedReason) async {
    try {
      return await _auth.authenticate(
        localizedReason: localizedReason,
        options: const AuthenticationOptions(stickyAuth: true),
      );
    } catch (_) {
      return false;
    }
  }
}

/// Optional local biometric app lock (`FR-AUTH-08`, `SEC-13`, `M2-13`).
/// Gates local app access after [lockTimeout] in background; never replaces
/// server authentication.
class BiometricLockService extends GetxService with WidgetsBindingObserver {
  BiometricLockService({
    required SecureStore secureStore,
    BiometricAuthDriver? driver,
    Clock? clock,
    this.lockTimeout = const Duration(minutes: 5),
  })  : _store = secureStore,
        _driver = driver ?? LocalAuthBiometricDriver(),
        _clock = clock ?? const SystemClock();

  static const _prefKey = 'biometric_unlock_enabled';

  final SecureStore _store;
  final BiometricAuthDriver _driver;
  final Clock _clock;
  final Duration lockTimeout;

  final isEnabled = false.obs;
  final isLocked = false.obs;
  DateTime? _backgroundedAt;

  Future<void> restore() async {
    final raw = await _store.read(_prefKey);
    isEnabled.value = raw == 'true';
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
  }

  Future<bool> canUseBiometrics() => _driver.isSupported();

  Future<bool> setEnabled(bool enabled) async {
    if (enabled) {
      final supported = await _driver.isSupported();
      if (!supported) return false;
      final ok = await _driver.authenticate(
        'Confirm your identity to enable biometric unlock',
      );
      if (!ok) return false;
    }
    isEnabled.value = enabled;
    await _store.write(_prefKey, enabled ? 'true' : 'false');
    if (!enabled) isLocked.value = false;
    return true;
  }

  void onBackgrounded() {
    if (isEnabled.value) {
      _backgroundedAt = _clock.now();
    }
  }

  void onResumed() {
    if (!isEnabled.value || _backgroundedAt == null) return;
    final elapsed = _clock.now().difference(_backgroundedAt!);
    if (elapsed >= lockTimeout) {
      isLocked.value = true;
    }
    _backgroundedAt = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      onBackgrounded();
    } else if (state == AppLifecycleState.resumed) {
      onResumed();
    }
  }

  Future<bool> unlock() async {
    final ok = await _driver.authenticate('Unlock AVENOR');
    if (ok) {
      isLocked.value = false;
    }
    return ok;
  }

  void clearOnSignOut() {
    isLocked.value = false;
    _backgroundedAt = null;
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }
}

/// Overlay gating local app content when [BiometricLockService.isLocked] is true.
class BiometricLockGate extends StatelessWidget {
  const BiometricLockGate({
    super.key,
    required this.service,
    required this.child,
    this.onSignOut,
  });

  final BiometricLockService service;
  final Widget child;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (!service.isLocked.value) return child;
      final colors = context.kColors;
      final type = context.kType;
      return Stack(
        fit: StackFit.expand,
        children: [
          child,
          Material(
            color: colors.background,
            child: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(KSpacing.s24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 360),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(
                          LucideIcons.fingerprint,
                          size: 48,
                          color: colors.selectedIndicator,
                        ),
                        const SizedBox(height: KSpacing.s16),
                        Text(
                          'AVENOR is locked',
                          textAlign: TextAlign.center,
                          style: type.h1.copyWith(color: colors.textPrimary),
                        ),
                        const SizedBox(height: KSpacing.s8),
                        Text(
                          'Verify with biometrics to resume your session.',
                          textAlign: TextAlign.center,
                          style: type.body.copyWith(color: colors.textSecondary),
                        ),
                        const SizedBox(height: KSpacing.s24),
                        KButton(
                          label: 'Unlock AVENOR',
                          icon: LucideIcons.lockOpen,
                          onPressed: service.unlock,
                        ),
                        if (onSignOut != null) ...[
                          const SizedBox(height: KSpacing.s12),
                          KButton(
                            label: 'Sign out',
                            variant: KButtonVariant.tertiary,
                            onPressed: onSignOut,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }
}
