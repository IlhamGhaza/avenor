import 'package:uuid/uuid.dart';

/// Generates client-side UUIDv7 identifiers (`ADR-006`).
abstract final class IdGen {
  static const _uuid = Uuid();
  static String v7() => _uuid.v7();
}
