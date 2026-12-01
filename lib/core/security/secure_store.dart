import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Abstraction over platform secure storage (`SECURITY_MOBILE.md` SEC-01/03).
abstract interface class SecureStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
  Future<void> deleteAll();

  /// Returns an existing 256-bit hex key for [dbKeyName] or generates one.
  Future<String> getOrCreateDbKey(String dbKeyName);
}

class FlutterSecureStore implements SecureStore {
  FlutterSecureStore({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
            );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);

  @override
  Future<void> deleteAll() => _storage.deleteAll();

  @override
  Future<String> getOrCreateDbKey(String dbKeyName) async {
    final existing = await read(dbKeyName);
    if (existing != null && existing.isNotEmpty) return existing;
    final bytes = List<int>.generate(32, (_) => Random.secure().nextInt(256));
    final generated = base64UrlEncode(bytes);
    await write(dbKeyName, generated);
    return generated;
  }
}

/// Test-only in-memory [SecureStore].
class InMemorySecureStore implements SecureStore {
  final Map<String, String> _data = {};

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;

  @override
  Future<void> delete(String key) async => _data.remove(key);

  @override
  Future<void> deleteAll() async => _data.clear();

  @override
  Future<String> getOrCreateDbKey(String dbKeyName) async {
    return _data.putIfAbsent(dbKeyName, () {
      final bytes = List<int>.generate(32, (_) => Random.secure().nextInt(256));
      return base64UrlEncode(bytes);
    });
  }
}
