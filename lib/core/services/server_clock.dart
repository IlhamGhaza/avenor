import 'dart:io';

import '../domain/clock.dart';

/// Tracks server-time offset from HTTP `Date` headers (`OFFLINE_SYNC_DESIGN.md` §10).
class ServerClock implements Clock {
  ServerClock({Clock? deviceClock})
      : _deviceClock = deviceClock ?? const SystemClock();

  final Clock _deviceClock;
  Duration _offset = Duration.zero;

  Duration get offset => _offset;

  @override
  DateTime now() => _deviceClock.now().add(_offset);

  /// Updates the offset from an RFC 1123 HTTP `Date` header value.
  void updateFromHttpDate(String? dateHeader) {
    if (dateHeader == null || dateHeader.isEmpty) return;
    try {
      final serverTime = HttpDate.parse(dateHeader).toUtc();
      _offset = serverTime.difference(_deviceClock.now());
    } on HttpException {
      // Ignore malformed Date headers.
    } on FormatException {
      // Ignore malformed Date headers.
    }
  }
}
