import '../../../../core/domain/result.dart';
import '../entities/auth_models.dart';

abstract interface class AuthRepository {
  Future<Result<AuthTokens>> login({
    required String email,
    required String password,
    required DevicePayload device,
  });

  Future<Result<AuthTokens>> refresh(String refreshToken);

  Future<Result<void>> logout();

  Future<Result<void>> forgotPassword(String email);

  Future<Result<void>> resetPassword({
    required String token,
    required String newPassword,
  });

  Future<Result<AuthTokens>> acceptInvitation({
    required String invitationToken,
    required String name,
    required String password,
    required DevicePayload device,
  });

  Future<Result<MeData>> getMe();

  Future<Result<AuthUser>> updateMe({
    String? name,
    String? phone,
    String? locale,
  });

  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<Result<List<UserSession>>> listSessions();

  Future<Result<void>> revokeSession(String sessionId);
}
