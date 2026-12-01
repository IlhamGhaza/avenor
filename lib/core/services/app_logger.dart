import 'dart:convert';
import 'dart:developer' as dev;

/// Structured logger with mandatory redaction (`SECURITY_MOBILE.md` SEC-12).
class AppLogger {
  AppLogger({
    required this.variant,
    this.sink,
  });

  final String variant;
  final void Function(String line)? sink;

  static const _sensitiveKeys = {
    'authorization',
    'token',
    'access_token',
    'refresh_token',
    'password',
    'secret',
    'signature',
    'email',
    'phone',
  };

  static final _bearerRegex = RegExp(
    r'Bearer\s+[A-Za-z0-9\-._~+/]+=*',
    caseSensitive: false,
  );
  static final _emailRegex = RegExp(
    r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}',
  );

  void info(String event, [Map<String, Object?> fields = const {}]) {
    _emit('INFO', event, fields);
  }

  void warn(String event, [Map<String, Object?> fields = const {}]) {
    _emit('WARN', event, fields);
  }

  void error(
    String event, [
    Map<String, Object?> fields = const {},
    Object? err,
    StackTrace? stackTrace,
  ]) {
    final merged = <String, Object?>{
      ...fields,
      if (err != null) 'error': redactString(err.toString()),
    };
    _emit('ERROR', event, merged, stackTrace: stackTrace);
  }

  void _emit(
    String level,
    String event,
    Map<String, Object?> fields, {
    StackTrace? stackTrace,
  }) {
    final sanitized = redactMap(fields);
    final payload = <String, Object?>{
      'level': level,
      'variant': variant,
      'event': event,
      ...sanitized,
    };
    final line = jsonEncode(payload);
    if (sink != null) {
      sink!(line);
    } else {
      dev.log(line, name: 'AVENOR', stackTrace: stackTrace);
    }
  }

  static Map<String, Object?> redactMap(Map<String, Object?> input) {
    final out = <String, Object?>{};
    for (final entry in input.entries) {
      final lower = entry.key.toLowerCase();
      if (_sensitiveKeys.any(lower.contains)) {
        out[entry.key] = '[REDACTED]';
      } else if (entry.value is Map<String, Object?>) {
        out[entry.key] = redactMap(entry.value! as Map<String, Object?>);
      } else if (entry.value is Map) {
        out[entry.key] = redactMap(
          (entry.value! as Map).cast<String, Object?>(),
        );
      } else if (entry.value is String) {
        out[entry.key] = redactString(entry.value! as String);
      } else {
        out[entry.key] = entry.value;
      }
    }
    return out;
  }

  static String redactString(String input) {
    return input
        .replaceAll(_bearerRegex, 'Bearer [REDACTED]')
        .replaceAll(_emailRegex, '[REDACTED_EMAIL]');
  }
}
