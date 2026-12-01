import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../../features/authentication/domain/entities/auth_models.dart';
import '../../features/authentication/domain/repositories/auth_repository.dart';
import '../config/app_config.dart';
import '../database/database_manager.dart';
import '../domain/result.dart';
import '../network/api_client.dart';
import '../services/app_logger.dart';
import 'secure_store.dart';

/// Holds the active authenticated session, tokens, cached `/v1/me`, and
/// active organization context (`FLUTTER_ARCHITECTURE.md` §6, `ADR-016`).
class SessionService extends GetxService implements AuthTokenProvider {
  SessionService({
    required SecureStore secureStore,
    required AppConfig config,
    required AppLogger logger,
    required DatabaseManager dbManager,
  })  : _store = secureStore,
        _config = config,
        _logger = logger,
        _dbManager = dbManager;

  static const _kAccessToken = 'access_token';
  static const _kRefreshToken = 'refresh_token';
  static const _kOrgId = 'organization_id';
  static const _kDeviceId = 'device_id';
  static const _kCachedMe = 'cached_me_json';

  final SecureStore _store;
  final AppConfig _config;
  final AppLogger _logger;
  final DatabaseManager _dbManager;

  AuthRepository? _authRepo;
  VoidCallback? _onSessionExpiredCallback;

  final me = Rxn<MeData>();
  final activeOrgId = RxnString();
  final isOfflineSession = false.obs;

  String? _accessToken;
  String? _refreshToken;

  void attachAuthRepository(
    AuthRepository repo, {
    VoidCallback? onSessionExpired,
  }) {
    _authRepo = repo;
    _onSessionExpiredCallback = onSessionExpired;
  }

  bool get hasTokens => _accessToken != null && _accessToken!.isNotEmpty;

  MeOrganization? get activeOrganization {
    final data = me.value;
    final orgId = activeOrgId.value;
    if (data == null || orgId == null) return null;
    for (final org in data.organizations) {
      if (org.id == orgId) return org;
    }
    return null;
  }

  Future<String> getOrCreateDeviceId() async {
    final existing = await _store.read(_kDeviceId);
    if (existing != null && existing.isNotEmpty) return existing;
    final created = const Uuid().v4();
    await _store.write(_kDeviceId, created);
    return created;
  }

  Future<DevicePayload> buildDevicePayload() async {
    final deviceId = await getOrCreateDeviceId();
    return DevicePayload(
      deviceId: deviceId,
      platform: !kIsWeb && Platform.isIOS ? 'ios' : 'android',
      clientApp: _config.flavor.wireValue,
      appVersion: _config.appVersion,
      deviceName: !kIsWeb && Platform.isIOS ? 'iOS Device' : 'Android Device',
    );
  }

  Future<void> restoreFromStorage() async {
    _accessToken = await _store.read(_kAccessToken);
    _refreshToken = await _store.read(_kRefreshToken);
    activeOrgId.value = await _store.read(_kOrgId);
    final cachedMeJson = await _store.read(_kCachedMe);
    if (cachedMeJson != null && cachedMeJson.isNotEmpty) {
      try {
        me.value = MeData.fromJson(
          jsonDecode(cachedMeJson) as Map<String, dynamic>,
        );
      } catch (_) {
        await _store.delete(_kCachedMe);
      }
    }
  }

  Future<void> saveTokens(AuthTokens tokens) async {
    _accessToken = tokens.accessToken;
    _refreshToken = tokens.refreshToken;
    await _store.write(_kAccessToken, tokens.accessToken);
    await _store.write(_kRefreshToken, tokens.refreshToken);
  }

  Future<void> saveMe(MeData data) async {
    me.value = data;
    isOfflineSession.value = false;
    await _store.write(_kCachedMe, jsonEncode(data.toJson()));

    // Auto-select single org, or clear invalid org id.
    if (data.organizations.length == 1) {
      await setActiveOrganization(data.organizations.first.id);
    } else if (activeOrgId.value != null) {
      final stillMember = data.organizations.any(
        (o) => o.id == activeOrgId.value,
      );
      if (!stillMember) {
        activeOrgId.value = null;
        await _store.delete(_kOrgId);
      }
    }
  }

  Future<void> setActiveOrganization(String orgId) async {
    final changed = activeOrgId.value != orgId;
    activeOrgId.value = orgId;
    await _store.write(_kOrgId, orgId);
    final userId = me.value?.user.id;
    if (userId != null && userId.isNotEmpty && (changed || !_dbManager.isOpen)) {
      await _dbManager.openFor(userId: userId, organizationId: orgId);
    }
  }

  Future<void> ensureDbOpen() async {
    final userId = me.value?.user.id;
    final orgId = activeOrgId.value;
    if (userId != null &&
        userId.isNotEmpty &&
        orgId != null &&
        orgId.isNotEmpty &&
        !_dbManager.isOpen) {
      await _dbManager.openFor(userId: userId, organizationId: orgId);
    }
  }

  Future<void> clearSession({bool callRemoteLogout = false}) async {
    if (callRemoteLogout && _authRepo != null && hasTokens) {
      await _authRepo!.logout();
    }
    await _dbManager.close();
    _accessToken = null;
    _refreshToken = null;
    me.value = null;
    activeOrgId.value = null;
    isOfflineSession.value = false;
    await _store.delete(_kAccessToken);
    await _store.delete(_kRefreshToken);
    await _store.delete(_kOrgId);
    await _store.delete(_kCachedMe);
    _logger.info('session_cleared');
  }

  @override
  Future<String?> getAccessToken() async => _accessToken;

  @override
  Future<String?> getOrganizationId() async => activeOrgId.value;

  @override
  Future<String?> refreshAccessToken() async {
    final rt = _refreshToken ?? await _store.read(_kRefreshToken);
    final repo = _authRepo;
    if (rt == null || rt.isEmpty || repo == null) return null;

    final result = await repo.refresh(rt);
    switch (result) {
      case Ok(:final value):
        await saveTokens(value);
        return value.accessToken;
      case Err():
        return null;
    }
  }

  @override
  Future<void> onSessionInvalidated() async {
    await clearSession();
    _onSessionExpiredCallback?.call();
  }
}
