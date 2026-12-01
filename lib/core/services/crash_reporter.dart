import 'package:flutter/foundation.dart';

import 'app_logger.dart';

/// Crash reporting abstraction tagged with the active variant (`M0-10`).
abstract interface class CrashReporter {
  void installGlobalHandlers();
  void recordError(
    Object error,
    StackTrace stackTrace, {
    String? reason,
    bool fatal = false,
  });
}

class LoggingCrashReporter implements CrashReporter {
  LoggingCrashReporter({
    required this.variant,
    required this.logger,
  });

  final String variant;
  final AppLogger logger;

  @override
  void installGlobalHandlers() {
    FlutterError.onError = (FlutterErrorDetails details) {
      recordError(
        details.exception,
        details.stack ?? StackTrace.current,
        reason: details.context?.toDescription(),
        fatal: true,
      );
    };

    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      recordError(error, stack, fatal: true);
      return true;
    };
  }

  @override
  void recordError(
    Object error,
    StackTrace stackTrace, {
    String? reason,
    bool fatal = false,
  }) {
    logger.error(
      'crash_recorded',
      {
        'variant': variant,
        'fatal': fatal,
        'reason': ?reason,
      },
      error,
      stackTrace,
    );
  }
}
