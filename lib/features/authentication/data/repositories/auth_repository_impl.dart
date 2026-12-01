import 'package:dio/dio.dart';

import '../../../../core/domain/app_failure.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/network/error_mapper.dart';
import '../../domain/entities/auth_models.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote);

  final AuthRemoteDataSource _remote;

  @override
  Future<Result<AuthTokens>> login({
    required String email,
    required String password,
    required DevicePayload device,
  }) =>
      _guard(() => _remote.login(email: email, password: password, device: device));

  @override
  Future<Result<AuthTokens>> refresh(String refreshToken) =>
      _guard(() => _remote.refresh(refreshToken));

  @override
  Future<Result<void>> logout() => _guard(_remote.logout);

  @override
  Future<Result<void>> forgotPassword(String email) =>
      _guard(() => _remote.forgotPassword(email));

  @override
  Future<Result<void>> resetPassword({
    required String token,
    required String newPassword,
  }) =>
      _guard(() => _remote.resetPassword(token: token, newPassword: newPassword));

  @override
  Future<Result<AuthTokens>> acceptInvitation({
    required String invitationToken,
    required String name,
    required String password,
    required DevicePayload device,
  }) =>
      _guard(
        () => _remote.acceptInvitation(
          invitationToken: invitationToken,
          name: name,
          password: password,
          device: device,
        ),
      );

  @override
  Future<Result<MeData>> getMe() => _guard(_remote.getMe);

  @override
  Future<Result<AuthUser>> updateMe({
    String? name,
    String? phone,
    String? locale,
  }) =>
      _guard(() => _remote.updateMe(name: name, phone: phone, locale: locale));

  @override
  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) =>
      _guard(
        () => _remote.changePassword(
          currentPassword: currentPassword,
          newPassword: newPassword,
        ),
      );

  @override
  Future<Result<List<UserSession>>> listSessions() =>
      _guard(_remote.listSessions);

  @override
  Future<Result<void>> revokeSession(String sessionId) =>
      _guard(() => _remote.revokeSession(sessionId));

  Future<Result<T>> _guard<T>(Future<T> Function() fn) async {
    try {
      return Ok(await fn());
    } on DioException catch (e) {
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }
}
