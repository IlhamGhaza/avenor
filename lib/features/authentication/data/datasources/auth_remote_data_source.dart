import 'package:dio/dio.dart';

import '../../../../core/utils/id_gen.dart';
import '../../domain/entities/auth_models.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._dio);

  final Dio _dio;

  Options _idempotent() => Options(headers: {'Idempotency-Key': IdGen.v7()});

  Future<AuthTokens> login({
    required String email,
    required String password,
    required DevicePayload device,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/v1/auth/login',
      data: {
        'email': email.trim(),
        'password': password,
        'device': device.toJson(),
      },
    );
    return _parseTokens(res.data!);
  }

  Future<AuthTokens> refresh(String refreshToken) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/v1/auth/refresh',
      data: {'refresh_token': refreshToken},
    );
    return _parseTokens(res.data!);
  }

  Future<void> logout() async {
    await _dio.post<dynamic>('/v1/auth/logout', data: const <String, dynamic>{});
  }

  Future<void> forgotPassword(String email) async {
    await _dio.post<dynamic>(
      '/v1/auth/password/forgot',
      data: {'email': email.trim()},
    );
  }

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    await _dio.post<dynamic>(
      '/v1/auth/password/reset',
      data: {
        'token': token.trim(),
        'new_password': newPassword,
      },
    );
  }

  Future<AuthTokens> acceptInvitation({
    required String invitationToken,
    required String name,
    required String password,
    required DevicePayload device,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/v1/auth/invitations/${Uri.encodeComponent(invitationToken.trim())}/accept',
      data: {
        'name': name.trim(),
        'password': password,
        'device': device.toJson(),
      },
    );
    return _parseTokens(res.data!);
  }

  Future<MeData> getMe() async {
    final res = await _dio.get<Map<String, dynamic>>('/v1/me');
    final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
    return MeData.fromJson(data);
  }

  Future<AuthUser> updateMe({
    String? name,
    String? phone,
    String? locale,
  }) async {
    final res = await _dio.patch<Map<String, dynamic>>(
      '/v1/me',
      data: {
        if (name != null) 'name': name,
        if (phone != null) 'phone': phone,
        if (locale != null) 'locale': locale,
      },
      options: _idempotent(),
    );
    final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
    return AuthUser.fromJson(data);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _dio.post<dynamic>(
      '/v1/me/password',
      data: {
        'current_password': currentPassword,
        'new_password': newPassword,
      },
      options: _idempotent(),
    );
  }

  Future<List<UserSession>> listSessions() async {
    final res = await _dio.get<Map<String, dynamic>>('/v1/me/sessions');
    final raw = res.data?['data'];
    if (raw is List) {
      return raw
          .whereType<Map<String, dynamic>>()
          .map(UserSession.fromJson)
          .toList();
    }
    return const [];
  }

  Future<void> revokeSession(String sessionId) async {
    await _dio.delete<dynamic>(
      '/v1/me/sessions/$sessionId',
      options: _idempotent(),
    );
  }

  AuthTokens _parseTokens(Map<String, dynamic> raw) {
    final data = raw['data'] as Map<String, dynamic>? ?? const {};
    return AuthTokens(
      accessToken: data['access_token'] as String? ?? '',
      refreshToken: data['refresh_token'] as String? ?? '',
      expiresIn: (data['expires_in'] as num?)?.toInt() ?? 900,
      user: AuthUser.fromJson(
        (data['user'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }
}
