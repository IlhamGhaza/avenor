import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../services/app_logger.dart';
import '../services/crash_reporter.dart';

/// SEC-05 — Optional TLS certificate pinning policy (`ADR-020`).
///
/// Pins are supplied at build time via `--dart-define=TLS_CERT_PINS=sha256/...,sha256/...`
/// (base64-encoded SHA-256 of DER-encoded X.509 certificate). When empty,
/// standard OS CA trust is used so CDN/certificate rotation does not brick
/// field devices.
final class TlsPinningPolicy {
  const TlsPinningPolicy(this.pins);

  final List<String> pins;

  bool get isEnabled => pins.isNotEmpty;

  /// Parses a comma-separated `--dart-define=TLS_CERT_PINS` string.
  factory TlsPinningPolicy.parse(String raw) {
    final parsed = raw
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    return TlsPinningPolicy(parsed);
  }

  /// Computes `sha256/<base64>` fingerprint of DER-encoded certificate bytes.
  static String fingerprintForDer(List<int> derBytes) {
    final digest = sha256.convert(derBytes);
    return 'sha256/${base64Encode(digest.bytes)}';
  }

  /// Returns true when pinning is disabled or [derBytes] matches one of [pins].
  bool verifyDer(List<int> derBytes) {
    if (!isEnabled) return true;
    final fp = fingerprintForDer(derBytes);
    return pins.contains(fp);
  }

  /// Attaches a certificate-verifying [IOHttpClientAdapter] to [dio] when enabled.
  void configureDio(Dio dio, {required String expectedHost}) {
    if (!isEnabled) return;
    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.badCertificateCallback = (cert, host, port) => false;
        return client;
      },
      validateCertificate: (cert, host, port) {
        if (cert == null) return false;
        if (host != expectedHost) return true;
        return verifyDer(cert.der);
      },
    );
  }
}

/// SEC-16 — Non-blocking root/jailbreak detection with telemetry signal.
///
/// Never blocks field devices; logs a structured signal and exposes
/// [isCompromised] so security UI can display a subtle warning.
class DeviceIntegrityService {
  DeviceIntegrityService({
    AppLogger? logger,
    CrashReporter? crashReporter,
    bool Function(String path)? fileExists,
    String? platformOverride,
  })  : _logger = logger,
        _crashReporter = crashReporter,
        _fileExists = fileExists ?? ((p) => File(p).existsSync()),
        _platform = platformOverride ?? _detectPlatform();

  final AppLogger? _logger;
  final CrashReporter? _crashReporter;
  final bool Function(String path) _fileExists;
  final String _platform;

  static const _androidIndicators = <String>[
    '/system/app/Superuser.apk',
    '/sbin/su',
    '/system/bin/su',
    '/system/xbin/su',
    '/data/local/xbin/su',
    '/data/local/bin/su',
    '/system/sd/xbin/su',
    '/sbin/.magisk',
  ];

  static const _iosIndicators = <String>[
    '/Applications/Cydia.app',
    '/Applications/Sileo.app',
    '/Library/MobileSubstrate/MobileSubstrate.dylib',
    '/bin/bash',
    '/usr/sbin/sshd',
    '/etc/apt',
  ];

  List<String> _matchedIndicators = const [];
  bool _checked = false;

  bool get isChecked => _checked;
  bool get isCompromised => _matchedIndicators.isNotEmpty;
  List<String> get matchedIndicators => List.unmodifiable(_matchedIndicators);

  /// Runs heuristic check and emits non-blocking telemetry if compromised.
  bool checkAndReport() {
    final probes = switch (_platform) {
      'android' => _androidIndicators,
      'ios' => _iosIndicators,
      _ => const <String>[],
    };
    final hits = <String>[];
    for (final path in probes) {
      try {
        if (_fileExists(path)) hits.add(path);
      } catch (_) {
        // Sandboxed stat failures are expected on normal devices.
      }
    }
    _matchedIndicators = hits;
    _checked = true;

    if (hits.isNotEmpty) {
      _logger?.warn('device_integrity_compromised', {
        'platform': _platform,
        'indicator_count': hits.length,
      });
      _crashReporter?.recordError(
        StateError('device_integrity_signal'),
        StackTrace.current,
        reason: 'device_integrity_compromised:$_platform:${hits.length}',
        fatal: false,
      );
    }
    return isCompromised;
  }

  static String _detectPlatform() {
    if (Platform.isAndroid) return 'android';
    if (Platform.isIOS) return 'ios';
    return 'other';
  }
}

/// SEC-14 — Reference-counted native screen protection (`FLAG_SECURE` on Android,
/// app-switcher blur on iOS) for signature and document-verification screens.
class ScreenProtectionService {
  ScreenProtectionService({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel(channelName);

  static const channelName = 'id.avenor/screen_security';

  final MethodChannel _channel;
  int _activeGuards = 0;

  bool get isProtected => _activeGuards > 0;
  int get activeGuardCount => _activeGuards;

  Future<void> acquire() async {
    _activeGuards++;
    if (_activeGuards == 1) {
      await _setNativeSecure(true);
    }
  }

  Future<void> release() async {
    if (_activeGuards <= 0) return;
    _activeGuards--;
    if (_activeGuards == 0) {
      await _setNativeSecure(false);
    }
  }

  Future<void> _setNativeSecure(bool enabled) async {
    try {
      await _channel.invokeMethod<void>('setSecure', {'enabled': enabled});
    } on MissingPluginException {
      // Gracefully ignored in unit tests and desktop/web targets.
    } catch (_) {
      // Never crash a signing flow due to platform channel availability.
    }
  }
}

/// Wraps a sensitive screen so `FLAG_SECURE` / iOS blur stays active while mounted.
class SecureScreenGuard extends StatefulWidget {
  const SecureScreenGuard({
    required this.child,
    this.service,
    super.key,
  });

  final Widget child;
  final ScreenProtectionService? service;

  @override
  State<SecureScreenGuard> createState() => _SecureScreenGuardState();
}

class _SecureScreenGuardState extends State<SecureScreenGuard> {
  ScreenProtectionService? _resolved;

  @override
  void initState() {
    super.initState();
    _resolved = widget.service ??
        (Get.isRegistered<ScreenProtectionService>()
            ? Get.find<ScreenProtectionService>()
            : null);
    _resolved?.acquire();
  }

  @override
  void dispose() {
    _resolved?.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
